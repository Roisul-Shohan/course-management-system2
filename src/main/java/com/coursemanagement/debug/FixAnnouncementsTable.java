package com.coursemanagement.debug;

import com.coursemanagement.util.DatabaseConnection;
import java.sql.*;

public class FixAnnouncementsTable {
    public static void main(String[] args) {
        System.out.println("=== FIXING ANNOUNCEMENTS TABLE ===");
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            
            // Check current table structure
            System.out.println("Checking current announcements table structure...");
            DatabaseMetaData metaData = conn.getMetaData();
            ResultSet columns = metaData.getColumns(null, null, "announcements", null);
            
            System.out.println("Current columns:");
            while (columns.next()) {
                System.out.println("- " + columns.getString("COLUMN_NAME") + " (" + columns.getString("TYPE_NAME") + ")");
            }
            
            // Add missing columns if they don't exist
            System.out.println("Adding missing columns...");
            
            String[] alterStatements = {
                "ALTER TABLE announcements ADD COLUMN course_name VARCHAR(255)",
                "ALTER TABLE announcements ADD COLUMN teacher_name VARCHAR(255)", 
                "ALTER TABLE announcements ADD COLUMN priority VARCHAR(20) DEFAULT 'medium'",
                "ALTER TABLE announcements MODIFY COLUMN course_id BIGINT",
                "ALTER TABLE announcements MODIFY COLUMN teacher_id BIGINT"
            };
            
            for (String sql : alterStatements) {
                try {
                    PreparedStatement stmt = conn.prepareStatement(sql);
                    stmt.executeUpdate();
                    System.out.println("SUCCESS: " + sql);
                    stmt.close();
                } catch (SQLException e) {
                    if (e.getMessage().contains("Duplicate column")) {
                        System.out.println("WARNING: Column already exists: " + sql);
                    } else {
                        System.out.println("ERROR: " + sql + " - " + e.getMessage());
                    }
                }
            }
            
            System.out.println("✅ Announcements table update completed!");
            
        } catch (SQLException e) {
            System.err.println("ERROR: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
