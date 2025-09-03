import com.sun.net.httpserver.HttpServer;
import com.sun.net.httpserver.HttpHandler;
import com.sun.net.httpserver.HttpExchange;
import java.io.*;
import java.net.*;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.TimeUnit;

public class SimpleServer {
    private static final int PORT = 8080;
    
    public static void main(String[] args) throws IOException {
        HttpServer server = HttpServer.create(new InetSocketAddress(PORT), 0);
        
        // Serve static files
        server.createContext("/", new StaticFileHandler());
        
        // API endpoints
        server.createContext("/api/register", new RegisterHandler());
        server.createContext("/api/verify-email", new VerifyEmailHandler());
        server.createContext("/api/login", new LoginHandler());
        
        server.setExecutor(null);
        server.start();
        
        System.out.println("Server started on http://localhost:" + PORT);
        System.out.println("Press Enter to stop the server...");
        System.in.read();
        server.stop(0);
    }
    
    static class StaticFileHandler implements HttpHandler {
        @Override
        public void handle(HttpExchange exchange) throws IOException {
            String path = exchange.getRequestURI().getPath();
            if (path.equals("/")) path = "/index.html";
            
            File file = new File("src/main/webapp" + path);
            if (file.exists() && file.isFile()) {
                String contentType = getContentType(path);
                exchange.getResponseHeaders().set("Content-Type", contentType);
                
                byte[] content = Files.readAllBytes(file.toPath());
                exchange.sendResponseHeaders(200, content.length);
                
                OutputStream os = exchange.getResponseBody();
                os.write(content);
                os.close();
            } else {
                String response = "404 Not Found";
                exchange.sendResponseHeaders(404, response.length());
                OutputStream os = exchange.getResponseBody();
                os.write(response.getBytes());
                os.close();
            }
        }
        
        private String getContentType(String path) {
            if (path.endsWith(".html")) return "text/html";
            if (path.endsWith(".css")) return "text/css";
            if (path.endsWith(".js")) return "application/javascript";
            if (path.endsWith(".json")) return "application/json";
            return "text/plain";
        }
    }
    
    static class RegisterHandler implements HttpHandler {
        @Override
        public void handle(HttpExchange exchange) throws IOException {
            if ("POST".equals(exchange.getRequestMethod())) {
                // Parse form data
                String body = new String(exchange.getRequestBody().readAllBytes());
                Map<String, String> params = parseFormData(body);
                
                // Simple validation
                String response;
                if (params.containsKey("email") && params.containsKey("username")) {
                    // Generate verification code
                    String verificationCode = String.format("%06d", (int)(Math.random() * 1000000));
                    
                    // In a real app, save to database and send email
                    System.out.println("Registration for: " + params.get("email"));
                    System.out.println("Verification code: " + verificationCode);
                    
                    // Send verification email using the email server
                    boolean emailSent = sendVerificationEmail(params.get("email"), params.get("fullName"), verificationCode);
                    
                    if (!emailSent) {
                        System.out.println("WARNING: Failed to send verification email. Make sure the email server is running.");
                        System.out.println("Run setup-gmail-easy.bat to configure your Gmail credentials.");
                        System.out.println("Then run start-email-server.bat to start the email server.");
                    }
                    
                    response = "{\"success\": true, \"message\": \"Registration successful! Verification code: " + verificationCode + "\", \"userId\": 1}";
                } else {
                    response = "{\"success\": false, \"message\": \"Missing required fields\"}";
                }
                
                exchange.getResponseHeaders().set("Content-Type", "application/json");
                exchange.getResponseHeaders().set("Access-Control-Allow-Origin", "*");
                exchange.sendResponseHeaders(200, response.length());
                
                OutputStream os = exchange.getResponseBody();
                os.write(response.getBytes());
                os.close();
            }
        }
    }
    
    static class VerifyEmailHandler implements HttpHandler {
        @Override
        public void handle(HttpExchange exchange) throws IOException {
            if ("POST".equals(exchange.getRequestMethod())) {
                String body = new String(exchange.getRequestBody().readAllBytes());
                Map<String, String> params = parseFormData(body);
                
                String response = "{\"success\": true, \"message\": \"Email verified successfully! Your account is now pending admin approval.\"}";
                
                exchange.getResponseHeaders().set("Content-Type", "application/json");
                exchange.getResponseHeaders().set("Access-Control-Allow-Origin", "*");
                exchange.sendResponseHeaders(200, response.length());
                
                OutputStream os = exchange.getResponseBody();
                os.write(response.getBytes());
                os.close();
            }
        }
    }
    
    static class LoginHandler implements HttpHandler {
        @Override
        public void handle(HttpExchange exchange) throws IOException {
            if ("POST".equals(exchange.getRequestMethod())) {
                String response = "{\"success\": true, \"message\": \"Login successful\", \"role\": \"student\"}";
                
                exchange.getResponseHeaders().set("Content-Type", "application/json");
                exchange.getResponseHeaders().set("Access-Control-Allow-Origin", "*");
                exchange.sendResponseHeaders(200, response.length());
                
                OutputStream os = exchange.getResponseBody();
                os.write(response.getBytes());
                os.close();
            }
        }
    }
    
    private static Map<String, String> parseFormData(String body) {
        Map<String, String> params = new HashMap<>();
        if (body != null && !body.isEmpty()) {
            String[] pairs = body.split("&");
            for (String pair : pairs) {
                String[] keyValue = pair.split("=");
                if (keyValue.length == 2) {
                    try {
                        params.put(
                            java.net.URLDecoder.decode(keyValue[0], "UTF-8"),
                            java.net.URLDecoder.decode(keyValue[1], "UTF-8")
                        );
                    } catch (Exception e) {
                        // Ignore malformed pairs
                    }
                }
            }
        }
        return params;
    }
    
    private static boolean sendVerificationEmail(String email, String fullName, String verificationCode) {
        try {
            // Connect to the email server running on localhost:3001
            URL url = new URL("http://localhost:3001/send-email");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setRequestProperty("Content-Type", "application/json");
            conn.setDoOutput(true);
            
            // Create JSON payload
            String jsonPayload = String.format("{\"email\":\"%s\",\"fullName\":\"%s\",\"verificationCode\":\"%s\"}", 
                                             email, fullName != null ? fullName : "User", verificationCode);
            
            // Send request
            try (OutputStream os = conn.getOutputStream()) {
                byte[] input = jsonPayload.getBytes("utf-8");
                os.write(input, 0, input.length);
            }
            
            // Get response
            int responseCode = conn.getResponseCode();
            if (responseCode == 200) {
                System.out.println("Verification email sent successfully to: " + email);
                return true;
            } else {
                System.out.println("Failed to send verification email. Response code: " + responseCode);
                return false;
            }
        } catch (Exception e) {
            System.out.println("Error sending verification email: " + e.getMessage());
            return false;
        }
    }
}
