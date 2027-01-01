package lx.nextgennpc;

import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Base64;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import javax.imageio.ImageIO;

import me.zed_0xff.zombie_buddy.Exposer;
import zombie.ZomboidFileSystem;

/**
 * Preguntas sueltas a un modelo mas grande que el que lleva a Amy, por el puente local (campo "model": "bueno" o
 * "profundo"). Nada espera en el hilo del juego: ask devuelve un numero y take, cuando llego, la respuesta.
 * Solo habla con esta PC: a un servidor de internet esas consultas no salen.
 */
@Exposer.LuaClass
public final class LXAsk {
    private LXAsk() {}

    private static final long SHOT_MS = 8000;
    private static final int WIDEST = 1000;
    private static final Map<Integer, String> DONE = new ConcurrentHashMap<>();
    private static HttpClient http;
    private static int last;

    public static boolean local(String endpoint) {
        try {
            String host = URI.create(endpoint.trim()).getHost();
            return "127.0.0.1".equals(host) || "localhost".equals(host);
        } catch (RuntimeException e) { return false; }
    }

    /** shot: nombre de una captura recien pedida al juego, o "". area: "x,y,ancho,alto" de la parte que importa. */
    public static int ask(String endpoint, String model, String system, String user, String shot, String area) {
        int id = ++last;
        if (!local(endpoint)) { DONE.put(id, "no|local"); return id; }
        Thread worker = new Thread(() -> {
            try { DONE.put(id, "ok|" + send(endpoint, model, system, user, shot.isEmpty() ? null : picture(shot, area))); }
            catch (java.net.ConnectException e) { DONE.put(id, "no|closed"); }
            catch (Exception e) { DONE.put(id, "no|" + e.getMessage()); }
        }, "LX ask");
        worker.setDaemon(true);
        worker.start();
        return id;
    }

    /** null mientras no llego; despues "ok|texto" o "no|motivo", una sola vez. */
    public static String take(int id) { return DONE.remove(id); }

    private static String send(String endpoint, String model, String system, String user, byte[] image) throws IOException, InterruptedException {
        synchronized (LXAsk.class) {
            if (http == null) http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(4)).build();
        }
        HttpRequest request = HttpRequest.newBuilder(URI.create(endpoint.trim().replaceAll("/+$", "") + "/chat/completions"))
            .timeout(Duration.ofSeconds(150)).header("Content-Type", "application/json")
            .POST(HttpRequest.BodyPublishers.ofString(body(model, system, user, image), StandardCharsets.UTF_8)).build();
        HttpResponse<String> response = http.send(request, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        String text = field(response.body(), response.statusCode() == 200 ? "content" : "message");
        if (response.statusCode() != 200) throw new IOException(text == null ? "HTTP " + response.statusCode() : text);
        if (text == null || text.isBlank()) throw new IOException("sin respuesta");
        return text;
    }

    public static String body(String model, String system, String user, byte[] image) {
        String content = image == null ? quote(user)
            : "[{\"type\":\"image_url\",\"image_url\":{\"url\":\"data:image/png;base64," + Base64.getEncoder().encodeToString(image) + "\"}},{\"type\":\"text\",\"text\":" + quote(user) + "}]";
        return "{\"model\":" + quote(model) + ",\"messages\":[{\"role\":\"system\",\"content\":" + quote(system) + "},{\"role\":\"user\",\"content\":" + content + "}]}";
    }

    public static String quote(String text) {
        StringBuilder out = new StringBuilder("\"");
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            if (c == '"' || c == '\\') out.append('\\').append(c);
            else if (c < ' ') out.append(String.format("\\u%04x", (int) c));
            else out.append(c);
        }
        return out.append('"').toString();
    }

    /** El primer campo de texto con ese nombre en un JSON. */
    public static String field(String json, String name) {
        java.util.regex.Matcher at = java.util.regex.Pattern.compile("\"" + name + "\"\\s*:\\s*\"").matcher(json);
        if (!at.find()) return null;
        StringBuilder out = new StringBuilder();
        for (int i = at.end(); i < json.length(); i++) {
            char c = json.charAt(i);
            if (c == '"') return out.toString();
            if (c != '\\') { out.append(c); continue; }
            if (++i >= json.length()) return null;
            char e = json.charAt(i);
            switch (e) {
                case 'n' -> out.append('\n');
                case 't' -> out.append('\t');
                case 'r', 'b', 'f' -> out.append(' ');
                case 'u' -> { out.append((char) Integer.parseInt(json.substring(i + 1, i + 5), 16)); i += 4; }
                default -> out.append(e);
            }
        }
        return null;
    }

    /** La captura, cuando el juego termina de escribirla: se recorta, se achica y se borra del disco. */
    private static byte[] picture(String shot, String area) throws IOException, InterruptedException {
        if (!shot.matches("[A-Za-z0-9_]+\\.png")) throw new IOException("captura");
        File file = new File(ZomboidFileSystem.instance.getScreenshotDir(), shot);
        try {
            for (long end = System.currentTimeMillis() + SHOT_MS; System.currentTimeMillis() < end; Thread.sleep(150)) {
                if (!file.isFile() || file.length() == 0) continue;
                BufferedImage image;
                try { image = ImageIO.read(file); } catch (IOException | RuntimeException half) { continue; } // a medio escribir
                if (image != null) return png(image, area);
            }
        } finally { file.delete(); }
        throw new IOException("captura");
    }

    public static byte[] png(BufferedImage image, String area) throws IOException {
        int x = 0, y = 0, w = image.getWidth(), h = image.getHeight();
        String[] parts = area.split(",");
        if (parts.length == 4) {
            x = Math.clamp((int) Double.parseDouble(parts[0]), 0, w - 1);
            y = Math.clamp((int) Double.parseDouble(parts[1]), 0, h - 1);
            w = Math.clamp((int) Double.parseDouble(parts[2]), 1, w - x);
            h = Math.clamp((int) Double.parseDouble(parts[3]), 1, h - y);
        }
        int step = Math.max(1, (w + WIDEST - 1) / WIDEST);
        BufferedImage small = new BufferedImage(w / step, h / step, BufferedImage.TYPE_INT_RGB);
        for (int j = 0; j < small.getHeight(); j++) for (int i = 0; i < small.getWidth(); i++) small.setRGB(i, j, image.getRGB(x + i * step, y + j * step));
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        ImageIO.write(small, "png", out);
        return out.toByteArray();
    }
}
