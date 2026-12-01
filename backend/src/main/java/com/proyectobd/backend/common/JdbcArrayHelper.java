package com.proyectobd.backend.common;

import java.sql.Array;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

/**
 * Utilidades para convertir arreglos TEXT[] de PostgreSQL con JDBC.
 */
public final class JdbcArrayHelper {

    private JdbcArrayHelper() {
    }

    public static List<String> toStringList(Array sqlArray) throws SQLException {
        if (sqlArray == null) {
            return List.of();
        }
        Object raw = sqlArray.getArray();
        if (raw == null) {
            return List.of();
        }
        if (raw instanceof String[] strings) {
            List<String> result = new ArrayList<>(strings.length);
            for (String item : strings) {
                if (item != null) {
                    result.add(item);
                }
            }
            return result;
        }
        if (raw instanceof Object[] objects) {
            List<String> result = new ArrayList<>(objects.length);
            for (Object item : objects) {
                if (item != null) {
                    result.add(item.toString());
                }
            }
            return result;
        }
        return List.of();
    }

    public static void setTextArray(PreparedStatement ps, int index, Connection conn, List<String> values)
            throws SQLException {
        if (values == null) {
            ps.setNull(index, Types.ARRAY, "_text");
            return;
        }
        String[] cleaned = values.stream()
                .filter(v -> v != null && !v.isBlank())
                .map(String::trim)
                .toArray(String[]::new);
        Array sqlArray = conn.createArrayOf("text", cleaned);
        ps.setArray(index, sqlArray);
    }

    public static void setNullableVarchar(PreparedStatement ps, int index, String value) throws SQLException {
        if (value == null || value.isBlank()) {
            ps.setNull(index, Types.VARCHAR);
        } else {
            ps.setString(index, value.trim());
        }
    }
}
