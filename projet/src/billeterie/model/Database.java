package billeterie.model;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class Database {

    public static Connection connect() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver"); // Charge explicitement le driver MySQL
        } catch (ClassNotFoundException e) {
            System.err.println("Driver MySQL non trouvé !");
            e.printStackTrace();
            throw new SQLException("Impossible de charger le driver MySQL", e);
        }
        return DriverManager.getConnection(
            DatabaseConfig.getDbUrl(),
            DatabaseConfig.getDbUsername(),
            DatabaseConfig.getDbPassword()
        );
    }
}
