package patient.utils;

import java.io.BufferedReader;
import java.io.File;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

public class QrCodeLauncher {

    private static final String PHP = "/usr/bin/php";
    private static final String SCRIPT =
        "/home/harena/Documents/ITU/S5/Framework Mr Naina/Info-Patient/autonome/genererQRcode.php";
    private static final long TIMEOUT_SECONDES = 60;

    // Un seul thread (pas de générations simultanées), en mode daemon
    private static final ExecutorService EXECUTEUR = Executors.newSingleThreadExecutor(r -> {
        Thread t = new Thread(r, "qr-launcher");
        t.setDaemon(true);
        return t;
    });

    /** Lance le script en arrière-plan : la page de l'utilisateur n'attend pas. */
    public static void lancerEnArrierePlan() {
        System.out.println("[QR] Lancement demandé");
        EXECUTEUR.submit(() -> {
            try {
                executer();
                System.out.println("[QR] Script PHP terminé avec succès");
            } catch (Exception e) {
                System.err.println("[QR] ÉCHEC : " + e.getMessage());
            }
        });
    }

    /** Lance le script et attend la fin (60 secondes maximum). */
    public static void executer() throws IOException, InterruptedException {
        File script = new File(SCRIPT);

        ProcessBuilder pb = new ProcessBuilder(PHP, script.getAbsolutePath());
        pb.directory(script.getParentFile());
        pb.redirectErrorStream(true);

        Process process = pb.start();

        // La sortie est lue dans un thread séparé pour que le timeout fonctionne
        Thread lecteur = new Thread(() -> {
            try (BufferedReader reader = new BufferedReader(
                    new InputStreamReader(process.getInputStream(), StandardCharsets.UTF_8))) {
                String ligne;
                while ((ligne = reader.readLine()) != null) {
                    System.out.println("[PHP] " + ligne);
                }
            } catch (IOException e) {
                // le processus a été arrêté : rien à faire
            }
        }, "qr-lecteur");
        lecteur.setDaemon(true);
        lecteur.start();

        if (!process.waitFor(TIMEOUT_SECONDES, TimeUnit.SECONDS)) {
            process.destroyForcibly();
            throw new IOException("Le script PHP a dépassé " + TIMEOUT_SECONDES + " secondes");
        }
        lecteur.join(2000);   // laisse le temps d'afficher les dernières lignes

        if (process.exitValue() != 0) {
            throw new IOException("Le script PHP a échoué (code " + process.exitValue() + ")");
        }
    }
}