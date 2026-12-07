// Christian Villera · HU-15.
package com.proyectobd.backend.rutas.service;

import com.proyectobd.backend.rutas.repository.ItinerariosRepository;
import com.proyectobd.backend.shared.api.Claves.RutaKey;
import java.io.ByteArrayInputStream;
import org.apache.pdfbox.Loader;
import org.apache.pdfbox.text.PDFTextStripper;
import org.apache.poi.ss.usermodel.DateUtil;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class ReporteHistorialTest {
    @Test
    void incluyeTodasLasPaginasYGeneraDocumentosLegibles() throws Exception {
        var datos = mock(ItinerariosRepository.class);
        var ruta = new RutaKey("Mérida", "Libertador", "Ruta de montaña");
        var json = new JsonMapper();
        var primeraPagina = json.createObjectNode();
        primeraPagina.put("totalElements", 101);
        primeraPagina.put("totalCompletados", 100);
        var filas = primeraPagina.putArray("items");
        for (int i = 0; i < 100; i++) {
            filas.addObject().put("fechaInicio", "2026-12-07T13:00:00.000000Z")
                .put("fechaFin", "2026-12-07T14:00:00.000000Z").put("completado", true);
        }
        var segundaPagina = json.createObjectNode();
        segundaPagina.putArray("items").addObject().put("fechaInicio", "2026-12-07T15:00:00.000000Z")
            .putNull("fechaFin").put("completado", false);
        when(datos.historial(eq(ruta), eq("visitante"), eq(0), eq(100), eq("2026"), any(String[].class)))
            .thenReturn(primeraPagina);
        when(datos.historial(eq(ruta), eq("visitante"), eq(1), eq(100), eq("2026"), any(String[].class)))
            .thenReturn(segundaPagina);

        var reporte = new ItinerariosService(datos).reporteHistorial(ruta, "visitante", "2026", "fechaInicio,asc");

        assertThat(reporte.recorridos()).hasSize(101);
        assertThat(reporte.completados()).isEqualTo(100);
        try (var pdf = Loader.loadPDF(reporte.pdf())) {
            assertThat(pdf.getNumberOfPages()).isGreaterThan(1);
            assertThat(new PDFTextStripper().getText(pdf)).contains("Ruta de montaña", "Mérida",
                "Búsqueda: 2026", "No completado", "Finalización");
        }
        try (var libro = new XSSFWorkbook(new ByteArrayInputStream(reporte.excel()))) {
            var tabla = libro.getSheet("Recorridos");
            var resumen = libro.getSheet("Resumen");
            var inicio = tabla.getRow(1).getCell(0);
            assertThat(tabla.getLastRowNum()).isEqualTo(101);
            assertThat(tabla.getPaneInformation().isFreezePane()).isTrue();
            assertThat(tabla.getCTWorksheet().getAutoFilter().getRef()).isEqualTo("A1:C102");
            assertThat(DateUtil.isCellDateFormatted(inicio)).isTrue();
            assertThat(inicio.getLocalDateTimeCellValue()).isEqualTo("2026-12-07T09:00:00");
            assertThat(tabla.getRow(101).getCell(1)).isNull();
            assertThat(tabla.getRow(101).getCell(2).getStringCellValue()).isEqualTo("No completado");
            assertThat(resumen.getRow(11).getCell(1).getNumericCellValue()).isEqualTo(100.0 / 101);
        }
    }
}
