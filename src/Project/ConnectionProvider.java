
package Project;
import java.sql.*;

/**
 *
 * @author jenis
 */
public class ConnectionProvider {
    public static Connection getCon()
    { 
        try
        {  Class.forName("com.mysql.jdbc.Driver");  
        String dbUrl = System.getenv("DB_URL") != null ? System.getenv("DB_URL") : "jdbc:mysql://localhost:3306/book_management_db";
        String dbUser = System.getenv("DB_USERNAME") != null ? System.getenv("DB_USERNAME") : "root";
        String dbPassword = System.getenv("DB_PASSWORD") != null ? System.getenv("DB_PASSWORD") : "";
        Connection con=DriverManager.getConnection(dbUrl, dbUser, dbPassword); 
        return con;
        }
        catch(Exception e)
        {
        System.out.println(e);
        return null;
                
        }
         
    }
    
  
}
