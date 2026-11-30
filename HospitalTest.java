
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.SQLException;

public class HospitalTest {

    public static void main(String[] args) {

        String url = "jdbc:mysql://localhost:3306/hospital_db";
        String user = "root";
        String password = "ViCtory@123";

        try (Connection con =
                DriverManager.getConnection(url, user, password)) {

            String sql =
                "INSERT INTO admissions VALUES (?, ?, ?, ?)";

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                // Attempt admission into a full ICU ward

                ps.setInt(1, 107);
                ps.setString(2, "Kumar");
                ps.setInt(3, 2);
                ps.setDate(4, java.sql.Date.valueOf("2026-11-30"));

                ps.executeUpdate();

                System.out.println("Admission successful");

            } catch (SQLException e) {

                System.out.println("Admission failed!");
                System.out.println("Error: " + e.getMessage());
                System.out.println("SQL State: " + e.getSQLState());
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
