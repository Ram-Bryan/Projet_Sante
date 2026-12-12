#!/usr/bin/env python3
"""
Consumer RabbitMQ :
  - Ecoute la queue des patients nouvellement crees
  - Pour chaque ID reçu, genere le QR code
  - Idempotent : si le QR existe dejà, on saute
"""

import os
import sys
import pika
import qrcode
from pathlib import Path
from dotenv import load_dotenv


# ----------------------------------------------------------------------
# Configuration
# ----------------------------------------------------------------------
def load_config(env_path: str = ".env") -> dict:
    if not os.path.isfile(env_path):
        raise FileNotFoundError(f"Fichier de config introuvable : {env_path}")

    load_dotenv(dotenv_path=env_path, override=True)

    required = ["PATIENT_WEB_URL", "CDN_ROOT",
                "RABBITMQ_HOST", "RABBITMQ_QUEUE"]
    missing = [k for k in required if not os.getenv(k)]
    if missing:
        raise KeyError(f"Variables manquantes : {', '.join(missing)}")

    return {
        "web_url_tpl": os.getenv("PATIENT_WEB_URL"),
        "cdn_root":    os.getenv("CDN_ROOT"),
        "rmq_host":    os.getenv("RABBITMQ_HOST"),
        "rmq_port":    int(os.getenv("RABBITMQ_PORT", "5672")),
        "rmq_user":    os.getenv("RABBITMQ_USER", "guest"),
        "rmq_pass":    os.getenv("RABBITMQ_PASSWORD", "guest"),
        "rmq_queue":   os.getenv("RABBITMQ_QUEUE"),
    }


# ----------------------------------------------------------------------
# Generation du QR
# ----------------------------------------------------------------------
def build_qr_path(cdn_root: str, patient_id) -> Path:
    return Path(cdn_root) / str(patient_id) / "qrcode" / f"{patient_id}-qrcode.jpeg"


def generate_qr(content: str, out_path: Path) -> None:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    qr = qrcode.QRCode(
        version=None,
        error_correction=qrcode.constants.ERROR_CORRECT_M,
        box_size=10,
        border=4,
    )
    qr.add_data(content)
    qr.make(fit=True)
    img = qr.make_image(fill_color="black", back_color="white")
    img.save(out_path, format="JPEG", quality=90)


def handle_patient_id(patient_id: str, cfg: dict) -> None:
    """Genere le QR code pour un ID patient donne."""
    pid = patient_id.strip()
    if not pid:
        print("[WARN] message vide, ignore")
        return

    qr_path = build_qr_path(cfg["cdn_root"], pid)

    if qr_path.exists():
        print(f"[SKIP] {pid} → {qr_path} existe dejà")
        return

    content = cfg["web_url_tpl"].replace("{id}", pid)
    generate_qr(content, qr_path)
    print(f"[OK]   {pid} → {qr_path}  ({content})")


# ----------------------------------------------------------------------
# Consumer
# ----------------------------------------------------------------------
def main():
    env_path = sys.argv[1] if len(sys.argv) > 1 else ".env"

    try:
        cfg = load_config(env_path)
    except (FileNotFoundError, KeyError) as e:
        print(f"[CONFIG ERROR] {e}")
        sys.exit(1)

    print(f"[CONFIG] QR content = {cfg['web_url_tpl']}")
    print(f"[CONFIG] CDN root   = {cfg['cdn_root']}")
    print(f"[CONFIG] RabbitMQ   = {cfg['rmq_host']}:{cfg['rmq_port']}  queue={cfg['rmq_queue']}\n")

    credentials = pika.PlainCredentials(cfg["rmq_user"], cfg["rmq_pass"])
    params = pika.ConnectionParameters(
        host=cfg["rmq_host"],
        port=cfg["rmq_port"],
        credentials=credentials,
        heartbeat=600,
        blocked_connection_timeout=300,
    )

    connection = pika.BlockingConnection(params)
    channel = connection.channel()

    # La queue est normalement dejà creee par Spring (durable).
    # On la redeclare de façon identique pour etre robuste au demarrage.
    channel.queue_declare(queue=cfg["rmq_queue"], durable=True)

    # On traite un message à la fois : evite les surcharges
    channel.basic_qos(prefetch_count=1)

    def on_message(ch, method, properties, body):
        try:
            patient_id = body.decode("utf-8")
            print(f"[RMQ] reçu id={patient_id}")
            handle_patient_id(patient_id, cfg)
            # ACK uniquement si tout s'est bien passe
            ch.basic_ack(delivery_tag=method.delivery_tag)
        except Exception as e:
            print(f"[ERR] traitement echoue : {e}")
            # On ne fait PAS d'ack : le message sera redelivre (ou ira en DLQ si configuree)
            # Pour eviter une boucle infinie, on peut faire basic_nack(requeue=False) :
            ch.basic_nack(delivery_tag=method.delivery_tag, requeue=False)

    channel.basic_consume(queue=cfg["rmq_queue"],
                          on_message_callback=on_message,
                          auto_ack=False)

    print("[RMQ] En attente de messages... (Ctrl+C pour quitter)")
    try:
        channel.start_consuming()
    except KeyboardInterrupt:
        print("\n[RMQ] Arret demande, fermeture...")
        channel.stop_consuming()
    finally:
        connection.close()


if __name__ == "__main__":
    main()