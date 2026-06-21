class RutValidator {
  static String? validate(String? value) {
    if (value == null || value.isEmpty) {
      return 'El RUT es obligatorio';
    }

    if (!value.contains('-')) {
      return 'Debe incluir el guion (ej: 12345678-K)';
    }

    String rutLimpio = value.replaceAll('.', '').replaceAll('-', '').replaceAll(' ', '').trim().toUpperCase();

    if (rutLimpio.length < 8) {
      return 'El RUT es muy corto';
    }

    String cuerpo = rutLimpio.substring(0, rutLimpio.length - 1);
    String dv = rutLimpio.substring(rutLimpio.length - 1);

    if (int.tryParse(cuerpo) == null) {
      return 'RUT inválido';
    }

    int suma = 0;
    int multiplicador = 2;

    for (int i = cuerpo.length - 1; i >= 0; i--) {
      suma += int.parse(cuerpo[i]) * multiplicador;
      multiplicador = multiplicador < 7 ? multiplicador + 1 : 2;
    }

    int dvEsperado = 11 - (suma % 11);
    String dvCalculado = dvEsperado == 11 ? '0' : (dvEsperado == 10 ? 'K' : dvEsperado.toString());

    if (dv != dvCalculado) {
      return 'El RUT no es válido';
    }

    return null; 
  }
}