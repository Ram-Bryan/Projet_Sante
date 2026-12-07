package service;

import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class PatientEventPublisher {

    private final RabbitTemplate rabbitTemplate;

    @Value("${app.rabbitmq.exchange}")
    private String exchange;

    @Value("${app.rabbitmq.routing-key}")
    private String routingKey;

    public PatientEventPublisher(RabbitTemplate rabbitTemplate) {
        this.rabbitTemplate = rabbitTemplate;
    }

    /**
     * Publie l'ID du patient nouvellement créé.
     * Le consumer Python générera le QR code.
     */
    public void publishPatientCreated(long patientId) {
        // On envoie juste l'ID sous forme de string
        rabbitTemplate.convertAndSend(exchange, routingKey, String.valueOf(patientId));
    }
}