// Christian Villera · infraestructura común de HU-15 a HU-28.
package com.proyectobd.backend.shared.api;

import java.util.List;

public record Pagina<T>(List<T> items, int page, int size, long totalElements) {}
