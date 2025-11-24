package com.coursemanagement.util;

import io.github.cdimascio.dotenv.Dotenv;
import org.mindrot.jbcrypt.BCrypt;

public class GenerateAdminHash {

    public static void main(String[] args) {
        Dotenv dotenv = Dotenv.configure().ignoreIfMissing().load();
        String password = dotenv.get("ADMIN_PASSWORD", "admin123");
        String hash = BCrypt.hashpw(password, BCrypt.gensalt());

        System.out.println("Password: " + password);
        System.out.println("BCrypt Hash: " + hash);

        // Verify the hash works
        boolean matches = BCrypt.checkpw(password, hash);
        System.out.println("Hash verification: " + matches);
    }
}
