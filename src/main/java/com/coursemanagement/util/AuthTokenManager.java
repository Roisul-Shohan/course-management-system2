package com.coursemanagement.util;

import com.coursemanagement.model.User;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

public class AuthTokenManager {
    private static final Map<String, TokenEntry> TOKEN_STORE = new ConcurrentHashMap<>();
    private static final long DEFAULT_TTL_SECONDS = 60L * 60L; // 1 hour

    public static String issueToken(User user) {
        String token = UUID.randomUUID().toString();
        TOKEN_STORE.put(token, new TokenEntry(user, Instant.now().plusSeconds(DEFAULT_TTL_SECONDS)));
        return token;
    }

    public static User validate(String token) {
        if (token == null || token.isEmpty()) return null;
        TokenEntry entry = TOKEN_STORE.get(token);
        if (entry == null) return null;
        if (Instant.now().isAfter(entry.expiresAt)) {
            TOKEN_STORE.remove(token);
            return null;
        }
        // Sliding expiration
        entry.expiresAt = Instant.now().plusSeconds(DEFAULT_TTL_SECONDS);
        return entry.user;
    }

    public static void invalidate(String token) {
        if (token != null) TOKEN_STORE.remove(token);
    }

    private static class TokenEntry {
        User user;
        Instant expiresAt;
        TokenEntry(User u, Instant exp) { this.user = u; this.expiresAt = exp; }
    }
}



