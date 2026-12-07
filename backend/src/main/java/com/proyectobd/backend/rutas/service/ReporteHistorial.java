// Christian Villera · HU-15.
package com.proyectobd.backend.rutas.service;

import com.proyectobd.backend.shared.api.Claves.RutaKey;
import java.awt.Color;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.PDPage;
import org.apache.pdfbox.pdmodel.PDPageContentStream;
import org.apache.pdfbox.pdmodel.common.PDRectangle;
import org.apache.pdfbox.pdmodel.font.PDType1Font;
import org.apache.pdfbox.pdmodel.font.Standard14Fonts;
import org.apache.poi.ss.SpreadsheetVersion;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.ss.util.CellRangeAddress;
import org.apache.poi.xssf.streaming.SXSSFWorkbook;

public record ReporteHistorial(RutaKey ruta, String busqueda, String campo, String sentido,
    LocalDateTime generado, long completados, List<Recorrido> recorridos) {

    private static final ZoneId CARACAS = ZoneId.of("America/Caracas");
    private static final DateTimeFormatter FECHA = DateTimeFormatter.ofPattern("dd/MM/uuuu HH:mm:ss");
    private static final String TITULO = "Historial de recorridos";
    private static final String[] COLUMNAS = {"Inicio", "Finalización", "Estado"};
    private static final Color AZUL = new Color(28, 53, 76);

    public record Recorrido(LocalDateTime inicio, LocalDateTime fin, boolean completado) {
        String estado() { return completado ? "Completado" : "No completado"; }
    }

    static LocalDateTime fechaLocal(String fecha) {
        return LocalDateTime.ofInstant(Instant.parse(fecha), CARACAS);
    }

    private double proporcion() {
        return recorridos.isEmpty() ? 0 : (double) completados / recorridos.size();
    }

    private String orden() {
        String etiqueta = switch (campo) {
            case "fechaFin" -> "Finalización";
            case "completado" -> "Estado";
            default -> "Inicio";
        };
        return etiqueta + ("asc".equals(sentido) ? " ascendente" : " descendente");
    }

    private String filtro() {
        return busqueda == null || busqueda.isEmpty() ? "Sin búsqueda" : busqueda;
    }

    public byte[] excel() throws IOException {
        try (var libro = new SXSSFWorkbook(100); var salida = new ByteArrayOutputStream()) {
            var titulo = libro.createCellStyle();
            var fuente = libro.createFont();
            fuente.setBold(true);
            fuente.setColor(IndexedColors.WHITE.getIndex());
            titulo.setFont(fuente);
            titulo.setFillForegroundColor(IndexedColors.DARK_BLUE.getIndex());
            titulo.setFillPattern(FillPatternType.SOLID_FOREGROUND);

            var fecha = libro.createCellStyle();
            fecha.setDataFormat(libro.createDataFormat().getFormat("dd/mm/yyyy hh:mm:ss"));
            var porcentaje = libro.createCellStyle();
            porcentaje.setDataFormat(libro.createDataFormat().getFormat("0.00%"));

            var resumen = libro.createSheet("Resumen");
            fila(resumen, 0, "Rutas Venezuela", TITULO);
            fila(resumen, 2, "Ruta", ruta.nombreRuta());
            fila(resumen, 3, "Estado", ruta.estadoOrigen());
            fila(resumen, 4, "Municipio", ruta.municipioOrigen());
            fila(resumen, 5, "Generación (Caracas)");
            celdaFecha(resumen.getRow(5), 1, generado, fecha);
            fila(resumen, 6, "Búsqueda", filtro());
            fila(resumen, 7, "Orden", orden());
            resumen.setFitToPage(true);
            resumen.getPrintSetup().setFitWidth((short) 1);
            resumen.getPrintSetup().setFitHeight((short) 0);
            resumen.setColumnWidth(0, 27 * 256);
            resumen.setColumnWidth(1, 80 * 256);
            for (int i : new int[] {2, 3, 4, 6}) {
                estiloEnvuelto(libro, resumen, i);
            }
            for (var celda : resumen.getRow(0)) celda.setCellStyle(titulo);
            numero(resumen, 8, "Total", recorridos.size());
            numero(resumen, 9, "Completados", completados);
            numero(resumen, 10, "No completados", recorridos.size() - completados);
            numero(resumen, 11, "Porcentaje de finalización", proporcion()).setCellStyle(porcentaje);

            int capacidad = SpreadsheetVersion.EXCEL2007.getMaxRows() - 1;
            int inicio = 0;
            int hoja = 1;
            do {
                var tabla = libro.createSheet(hoja == 1 ? "Recorridos" : "Recorridos " + hoja);
                fila(tabla, 0, COLUMNAS);
                for (var celda : tabla.getRow(0)) celda.setCellStyle(titulo);
                int cantidad = Math.min(capacidad, recorridos.size() - inicio);
                for (int i = 0; i < cantidad; i++) {
                    var recorrido = recorridos.get(inicio + i);
                    var fila = tabla.createRow(i + 1);
                    celdaFecha(fila, 0, recorrido.inicio(), fecha);
                    if (recorrido.fin() != null) celdaFecha(fila, 1, recorrido.fin(), fecha);
                    fila.createCell(2).setCellValue(recorrido.estado());
                }
                tabla.createFreezePane(0, 1);
                tabla.setAutoFilter(new CellRangeAddress(0, cantidad, 0, 2));
                tabla.setFitToPage(true);
                tabla.getPrintSetup().setFitWidth((short) 1);
                tabla.getPrintSetup().setFitHeight((short) 0);
                tabla.setColumnWidth(0, 24 * 256);
                tabla.setColumnWidth(1, 24 * 256);
                tabla.setColumnWidth(2, 20 * 256);
                inicio += cantidad;
                hoja++;
            } while (inicio < recorridos.size());
            libro.write(salida);
            return salida.toByteArray();
        }
    }

    private static void estiloEnvuelto(Workbook libro, Sheet hoja, int indice) {
        var estilo = libro.createCellStyle();
        estilo.setWrapText(true);
        var fila = hoja.getRow(indice);
        fila.setHeightInPoints(16 * (1 + fila.getCell(1).getStringCellValue().length() / 72));
        fila.getCell(1).setCellStyle(estilo);
    }

    private static void fila(Sheet hoja, int indice, String... valores) {
        var fila = hoja.createRow(indice);
        for (int i = 0; i < valores.length; i++) fila.createCell(i).setCellValue(valores[i]);
    }

    private static Cell numero(Sheet hoja, int indice, String etiqueta, double valor) {
        fila(hoja, indice, etiqueta);
        var celda = hoja.getRow(indice).createCell(1);
        celda.setCellValue(valor);
        return celda;
    }

    private static Cell celdaFecha(Row fila, int columna, LocalDateTime valor, CellStyle estilo) {
        var celda = fila.createCell(columna);
        celda.setCellValue(valor);
        celda.setCellStyle(estilo);
        return celda;
    }

    public byte[] pdf() throws IOException {
        try (var documento = new PDDocument(); var salida = new ByteArrayOutputStream()) {
            documento.getDocumentInformation().setTitle(TITULO + " | Rutas Venezuela");
            var normal = new PDType1Font(Standard14Fonts.FontName.HELVETICA);
            var negrita = new PDType1Font(Standard14Fonts.FontName.HELVETICA_BOLD);
            var lineas = new ArrayList<String>();
            for (String texto : List.of("Ruta: " + ruta.nombreRuta(), "Estado: " + ruta.estadoOrigen()
                    + "   |   Municipio: " + ruta.municipioOrigen(),
                    "Generado: " + FECHA.format(generado) + " (Caracas)",
                    "Total: " + recorridos.size() + "   |   Completados: " + completados
                    + "   |   No completados: " + (recorridos.size() - completados)
                    + "   |   Finalización: " + String.format(Locale.forLanguageTag("es-VE"), "%.2f %%", proporcion() * 100),
                    "Búsqueda: " + filtro(), "Orden: " + orden())) {
                lineas.addAll(envolver(normal, texto));
            }

            int filasPorPagina = (int) ((700 - lineas.size() * 14 - 26 - 64) / 20);
            int paginas = Math.max(1, (int) ((recorridos.size() + (long) filasPorPagina - 1) / filasPorPagina));
            for (int pagina = 0; pagina < paginas; pagina++) {
                var hoja = new PDPage(PDRectangle.A4);
                documento.addPage(hoja);
                try (var lienzo = new PDPageContentStream(documento, hoja)) {
                    texto(lienzo, negrita, 22, 42, 783, "Rutas Venezuela", AZUL);
                    texto(lienzo, negrita, 15, 42, 755, TITULO, AZUL);
                    float y = 720;
                    for (String linea : lineas) {
                        texto(lienzo, normal, 10, 42, y, linea, AZUL);
                        y -= 14;
                    }
                    y -= 16;
                    fondo(lienzo, y, AZUL);
                    texto(lienzo, negrita, 10, 50, y, COLUMNAS[0], Color.WHITE);
                    texto(lienzo, negrita, 10, 226, y, COLUMNAS[1], Color.WHITE);
                    texto(lienzo, negrita, 10, 402, y, COLUMNAS[2], Color.WHITE);
                    int inicio = pagina * filasPorPagina;
                    int fin = Math.min(recorridos.size(), inicio + filasPorPagina);
                    for (int i = inicio; i < fin; i++) {
                        var recorrido = recorridos.get(i);
                        y -= 20;
                        if (i % 2 == 0) fondo(lienzo, y, new Color(236, 242, 247));
                        texto(lienzo, normal, 10, 50, y, FECHA.format(recorrido.inicio()), AZUL);
                        texto(lienzo, normal, 10, 226, y, recorrido.fin() == null ? "—" : FECHA.format(recorrido.fin()), AZUL);
                        texto(lienzo, normal, 10, 402, y, recorrido.estado(), AZUL);
                    }
                    if (recorridos.isEmpty()) {
                        texto(lienzo, normal, 10, 50, y - 22, "Sin recorridos para estos filtros.", AZUL);
                    }
                    texto(lienzo, normal, 9, 42, 40, "Página " + (pagina + 1) + " de " + paginas, AZUL);
                }
            }
            documento.save(salida);
            return salida.toByteArray();
        }
    }

    private static List<String> envolver(PDType1Font fuente, String texto) throws IOException {
        var lineas = new ArrayList<String>();
        var linea = new StringBuilder();
        for (int punto : texto.codePoints().toArray()) {
            String letra = Character.isWhitespace(punto) ? " " : Character.toString(punto);
            try {
                fuente.encode(letra);
            } catch (IllegalArgumentException noRepresentable) {
                letra = "?";
            }
            if (fuente.getStringWidth(linea.toString() + letra) / 100 > 508) {
                lineas.add(linea.toString());
                linea.setLength(0);
            }
            linea.append(letra);
        }
        lineas.add(linea.toString());
        return lineas;
    }

    private static void fondo(PDPageContentStream lienzo, float y, Color color) throws IOException {
        lienzo.setNonStrokingColor(color);
        lienzo.addRect(42, y - 6, 511, 20);
        lienzo.fill();
    }

    private static void texto(PDPageContentStream lienzo, PDType1Font fuente, int tamano,
                              float x, float y, String valor, Color color) throws IOException {
        lienzo.beginText();
        lienzo.setNonStrokingColor(color);
        lienzo.setFont(fuente, tamano);
        lienzo.newLineAtOffset(x, y);
        lienzo.showText(valor);
        lienzo.endText();
    }
}
