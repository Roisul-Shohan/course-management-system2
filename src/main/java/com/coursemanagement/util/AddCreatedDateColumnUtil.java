package com.coursemanagement.util;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class AddCreatedDateColumnUtil {
    public static void main(String[] args) {
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;
        try {
            conn = DatabaseConnection.getConnection();

            // Check if column exists
            String checkSql = "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS " +
                              "WHERE TABLE_SCHEMA = 'course_management' " +
                              "AND TABLE_NAME = 'announcements' " +
                              "AND COLUMN_NAME = 'created_date'";
            stmt = conn.createStatement();
            rs = stmt.executeQuery(checkSql);

            if (!rs.next()) {
                // Column doesn't exist, add it
                String alterSql = "ALTER TABLE announcements ADD COLUMN created_date DATETIME DEFAULT CURRENT_TIMESTAMP";
                stmt.executeUpdate(alterSql);
                System.out.println("Added created_date column to announcements table.");
            } else {
                System.out.println("created_date column already exists in announcements table.");
            }

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            if (rs != null) {
                try {
                    rs.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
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