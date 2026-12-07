package config;

import org.springframework.amqp.core.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class RabbitConfig {

    @Value("${app.rabbitmq.queue}")
    private String queue;

    @Value("${app.rabbitmq.exchange}")
    private String exchange;

    @Value("${app.rabbitmq.routing-key}")
    private String routingKey;

    @Bean
    public Queue patientQueue() {
        // durable = true : la queue survit à un redémarrage de RabbitMQ
        return QueueBuilder.durable(queue).build();
    }

    @Bean
    public TopicExchange patientExchange() {
        return new TopicExchange(exchange);
    }

    @Bean
    public Binding binding(Queue patientQueue, TopicExchange patientExchange) {
        return BindingBuilder.bind(patientQueue).to(patientExchange).with(routingKey);
    }
}