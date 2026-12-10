USE projet_sante;

INSERT INTO role (libelle) VALUES ('medecin');

CREATE TABLE batiment (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL UNIQUE
);

-- Profil médecin : même modèle que patient (un médecin a toujours un compte)
CREATE TABLE medecin (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    utilisateur_id BIGINT NOT NULL UNIQUE,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    specialite VARCHAR(100),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_medecin_utilisateur
        FOREIGN KEY (utilisateur_id) REFERENCES utilisateur(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE consultation (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    patient_id BIGINT NOT NULL,
    medecin_id BIGINT NOT NULL,
    batiment_id INT NOT NULL,
    date_consultation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tension_systolique SMALLINT NOT NULL,
    tension_diastolique SMALLINT NOT NULL,
    poids DECIMAL(5,2) NOT NULL,          -- kg
    temperature DECIMAL(4,1) NOT NULL,    -- °C
    bpm SMALLINT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_consultation_patient_date (patient_id, date_consultation),

    CONSTRAINT fk_consultation_patient
        FOREIGN KEY (patient_id) REFERENCES patient(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_consultation_medecin
        FOREIGN KEY (medecin_id) REFERENCES medecin(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_consultation_batiment
        FOREIGN KEY (batiment_id) REFERENCES batiment(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE medicament (
    id INT AUTO_INCREMENT PRIMARY KEY,
    libelle VARCHAR(150) NOT NULL UNIQUE,
    description TEXT,
    unite VARCHAR(30) NOT NULL DEFAULT 'comprimé'   -- comprimé, ml, sachet...
);

-- Une ordonnance par consultation (retire UNIQUE si plusieurs sont possibles)
CREATE TABLE ordonnance (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    consultation_id BIGINT NOT NULL UNIQUE,
    date_ordonnance DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ordonnance_consultation
        FOREIGN KEY (consultation_id) REFERENCES consultation(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Table d'association ordonnance <-> medicament, avec la posologie
CREATE TABLE ordonnance_medicament (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    ordonnance_id BIGINT NOT NULL,
    medicament_id INT NOT NULL,
    dose_matin DECIMAL(4,2) NOT NULL DEFAULT 0,
    dose_midi  DECIMAL(4,2) NOT NULL DEFAULT 0,
    dose_soir  DECIMAL(4,2) NOT NULL DEFAULT 0,
    duree_jours SMALLINT NOT NULL,
    instructions VARCHAR(255),            -- ex : "après le repas"

    UNIQUE KEY uk_ordonnance_medicament (ordonnance_id, medicament_id),
    CONSTRAINT chk_dose_positive CHECK (dose_matin + dose_midi + dose_soir > 0),
    CONSTRAINT chk_duree_positive CHECK (duree_jours > 0),

    CONSTRAINT fk_om_ordonnance
        FOREIGN KEY (ordonnance_id) REFERENCES ordonnance(id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_om_medicament
        FOREIGN KEY (medicament_id) REFERENCES medicament(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);