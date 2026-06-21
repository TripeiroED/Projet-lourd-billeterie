package billeterie.model;

/**
 * Centralise la configuration de connexion à la base de données.
 *
 * Ordre de résolution pour chaque paramètre :
 *   1. Propriété système JVM (-Ddb.url, -Ddb.user, -Ddb.password)
 *   2. Variable d'environnement (DB_URL, DB_USER, DB_PASSWORD)
 *   3. Valeur par défaut de développement (localhost)
 *
 * En production, l'application est lancée avec les propriétés système
 * (voir build.sh / exe.bat) ou les variables d'environnement pointant
 * vers la base RDS. Aucun identifiant de production n'est codé en dur.
 */
public class DatabaseConfig {

    private static final String DEFAULT_URL =
        "jdbc:mysql://localhost:3306/billeterie_db"
        + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String DEFAULT_USER = "root";
    private static final String DEFAULT_PASSWORD = "";

    private static String resolve(String sysProp, String envVar, String fallback) {
        String value = System.getProperty(sysProp);
        if (value == null || value.isBlank()) {
            value = System.getenv(envVar);
        }
        if (value == null || value.isBlank()) {
            value = fallback;
        }
        return value;
    }

    public static String getDbUrl() {
        return resolve("db.url", "DB_URL", DEFAULT_URL);
    }

    public static String getDbUsername() {
        return resolve("db.user", "DB_USER", DEFAULT_USER);
    }

    public static String getDbPassword() {
        return resolve("db.password", "DB_PASSWORD", DEFAULT_PASSWORD);
    }
}
