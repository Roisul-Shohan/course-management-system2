package com.coursemanagement.util;

import java.sql.Connection;
import java.sql.Statement;
import java.sql.SQLException;

public class FixTeacherIdUtil {
    public static void main(String[] args) {
        Connection conn = null;
        Statement stmt = null;
        try {
            conn = DatabaseConnection.getConnection();
            stmt = conn.createStatement();

            // Update non-numeric teacher_id to 0
            String updateSql = "UPDATE announcements SET teacher_id = 0 WHERE teacher_id NOT REGEXP '^[0-9]+$'";
            stmt.executeUpdate(updateSql);
            System.out.println("Updated non-numeric teacher_ids to 0.");

            // Alter column to BIGINT
            String alterSql = "ALTER TABLE announcements MODIFY COLUMN teacher_id BIGINT";
            stmt.executeUpdate(alterSql);
            System.out.println("Altered teacher_id column to BIGINT.");

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            if (stmt != null) {
                try {
                    stmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
            DatabaseConnection.closeConnection(conn);
        }
    }
}