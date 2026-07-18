package com.smartqueue.util;

import java.math.BigInteger;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/**
 * Thin utility to hash passwords with SHA-256.
 * In a real production system prefer BCrypt; SHA-256 is used
 * here to keep the project dependency-free.
 */
public class PasswordUtil {

    public static String sha256(String input) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(input.getBytes());
            BigInteger number = new BigInteger(1, hash);
            StringBuilder hex = new StringBuilder(number.toString(16));
            while (hex.length() < 64)
                hex.insert(0, '0');
            return hex.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("SHA-256 not available", e);
        }
    }

    private PasswordUtil() {
    }
}
