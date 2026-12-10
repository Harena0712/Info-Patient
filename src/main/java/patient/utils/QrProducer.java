package patient.utils;

import com.rabbitmq.client.Channel;
import com.rabbitmq.client.Connection;
import com.rabbitmq.client.ConnectionFactory;
import com.rabbitmq.client.MessageProperties;

import java.nio.charset.StandardCharsets;

public class QrProducer {

    private static final String QUEUE = "qrcode.generer";
    private static Connection connection;

    private static synchronized Connection getConnection() throws Exception {
        if (connection == null || !connection.isOpen()) {
            ConnectionFactory factory = new ConnectionFactory();
            factory.setHost("localhost");
            factory.setPort(5672);
            factory.setUsername("guest");
            factory.setPassword("guest");
            connection = factory.newConnection("info-patient-producer");
        }
        return connection;
    }

    public static void demanderQrCode(int patientId) {
        try (Channel channel = getConnection().createChannel()) {
            channel.queueDeclare(QUEUE, true, false, false, null);   // durable
            String message = "{\"id\":" + patientId + "}";
            channel.basicPublish("", QUEUE,
                MessageProperties.PERSISTENT_TEXT_PLAIN,             // survit à un redémarrage
                message.getBytes(StandardCharsets.UTF_8));
            System.out.println("[QR] Message envoyé pour le patient " + patientId);
        } catch (Exception e) {
            // L'enregistrement du patient ne doit pas échouer à cause de RabbitMQ
            System.err.println("[QR] Envoi impossible : " + e.getMessage());
        }
    }
}