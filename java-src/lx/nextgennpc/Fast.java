package lx.nextgennpc;

/**
 * La cuenta mas pesada del modelo de significado (MiniLM.linear), con el mismo resultado bit a bit.
 * El original suma sobre dos arreglos con desplazamientos distintos, y asi el compilador de Java no la vuelve
 * vectorial: va de a un numero. Aca cada suma es fila[k] += v * pesos[k], con los dos arreglos desde cero, que si
 * se compila de a 8 numeros. Para cada salida los terminos se suman en el mismo orden que antes.
 */
public final class Fast {
    private Fast() {}

    public static long calls;

    public static float[] linear(float[] x, int rows, int in, float[] w, float[] b, int out) {
        calls++;
        float[][] y = new float[rows][];
        for (int r = 0; r < rows; r++) y[r] = java.util.Arrays.copyOf(b, out);
        float[] weights = new float[out];
        for (int j = 0; j < in; j++) {
            System.arraycopy(w, j * out, weights, 0, out);
            for (int r = 0; r < rows; r++) {
                float v = x[r * in + j];
                if (v != 0.0F) axpy(y[r], v, weights, out);
            }
        }
        float[] flat = new float[rows * out];
        for (int r = 0; r < rows; r++) System.arraycopy(y[r], 0, flat, r * out, out);
        return flat;
    }

    private static void axpy(float[] row, float v, float[] weights, int n) {
        for (int k = 0; k < n; k++) row[k] += v * weights[k];
    }
}
