package com.example.user.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.integration.annotation.ServiceActivator;
import org.springframework.integration.channel.DirectChannel;
import org.springframework.integration.config.EnableIntegration;
import org.springframework.integration.dsl.IntegrationFlow;
import org.springframework.integration.handler.LoggingHandler;
import org.springframework.messaging.MessageChannel;

@Configuration
@EnableIntegration
public class IntegrationConfig {

    @Bean
    public MessageChannel userEventChannel() {
        return new DirectChannel();
    }

    @Bean
    public MessageChannel userNotificationChannel() {
        return new DirectChannel();
    }

    @Bean
    public IntegrationFlow userProcessingFlow() {
        return IntegrationFlow.from("userEventChannel")
                .log(LoggingHandler.Level.INFO, "user.processing", "Processing user event: ")
                .channel("userNotificationChannel")
                .get();
    }

    @ServiceActivator(inputChannel = "userNotificationChannel")
    public void handleUserNotification(Object payload) {
        // This would typically send notifications to other services
        System.out.println("User notification: " + payload);
    }
}