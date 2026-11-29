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

    // Un seul thread : deux générations ne se lancent jamais en même temps
    private static final ExecutorService EXECUTEUR = Executors.newSingleThreadExecutor();

    /** Lance le script en arrière-plan : la page de l'utilisateur n'attend pas. */
    public static void lancerEnArrierePlan() {
        EXECUTEUR.submit(() -> {
            try {
                executer();
            } catch (Exception e) {
                System.err.println("Génération des QR codes impossible : " + e.getMessage());
            }
        });
    }

    /** Lance le script et attend la fin. */
    public static void executer() throws IOException, InterruptedException {
        File script = new File(SCRIPT);

        ProcessBuilder pb = new ProcessBuilder(PHP, script.getAbsolutePath());
        pb.directory(script.getParentFile());   // dossier du script : trouve vendor/
        pb.redirectErrorStream(true);           // fusionne erreurs et sortie

        Process process = pb.start();

        // Lire la sortie, sinon le processus peut se bloquer si elle est volumineuse
        try (BufferedReader reader = new BufferedReader(
                new InputStreamReader(process.getInputStream(), StandardCharsets.UTF_8))) {
            String ligne;
            while ((ligne = reader.readLine()) != null) {
                System.out.println("[PHP] " + ligne);
            }
        }

        if (!process.waitFor(TIMEOUT_SECONDES, TimeUnit.SECONDS)) {
            process.destroyForcibly();
            throw new IOException("Le script PHP a dépassé " + TIMEOUT_SECONDES + " secondes");
        }
        if (process.exitValue() != 0) {
            throw new IOException("Le script PHP a échoué (code " + process.exitValue() + ")");
        }
    }
}