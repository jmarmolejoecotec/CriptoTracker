class Formateadores {
  static String formatearDolares(double? valor) {
    if (valor == null) return 'N/D';
    final valorAbsoluto = valor.abs();
    final signo = valor < 0 ? '-' : '';

    if (valorAbsoluto >= 1000) {
      return '$signo\$${_agregarSeparadorMiles(valorAbsoluto.toStringAsFixed(2))}';
    }
    if (valorAbsoluto >= 1) {
      return '$signo\$${valorAbsoluto.toStringAsFixed(2)}';
    }
    if (valorAbsoluto >= 0.01) {
      return '$signo\$${valorAbsoluto.toStringAsFixed(4)}';
    }
    return '$signo\$${valorAbsoluto.toStringAsFixed(6)}';
  }

  static String formatearCompacto(double? valor) {
    if (valor == null) return 'N/D';
    final valorAbsoluto = valor.abs();
    final signo = valor < 0 ? '-' : '';

    if (valorAbsoluto >= 1e12) {
      return '$signo\$${(valorAbsoluto / 1e12).toStringAsFixed(2)} T';
    }
    if (valorAbsoluto >= 1e9) {
      return '$signo\$${(valorAbsoluto / 1e9).toStringAsFixed(2)} B';
    }
    if (valorAbsoluto >= 1e6) {
      return '$signo\$${(valorAbsoluto / 1e6).toStringAsFixed(2)} M';
    }
    if (valorAbsoluto >= 1e3) {
      return '$signo\$${(valorAbsoluto / 1e3).toStringAsFixed(2)} K';
    }
    return '$signo\$${valorAbsoluto.toStringAsFixed(2)}';
  }

  static String formatearPorcentaje(double? valor) {
    if (valor == null) return '0.00%';
    final signo = valor > 0 ? '+' : '';
    return '$signo${valor.toStringAsFixed(2)}%';
  }

  static String formatearCirculante(double? valor, String simbolo) {
    if (valor == null) return 'N/D';
    final simboloMayus = simbolo.toUpperCase();
    if (valor >= 1e9) {
      return '${(valor / 1e9).toStringAsFixed(2)} B $simboloMayus';
    }
    if (valor >= 1e6) {
      return '${(valor / 1e6).toStringAsFixed(2)} M $simboloMayus';
    }
    if (valor >= 1e3) {
      return '${(valor / 1e3).toStringAsFixed(2)} K $simboloMayus';
    }
    return '${valor.toStringAsFixed(0)} $simboloMayus';
  }

  static String _agregarSeparadorMiles(String textoNumero) {
    final partes = textoNumero.split('.');
    final parteEntera = partes[0];
    final acumulador = StringBuffer();

    for (var indice = 0; indice < parteEntera.length; indice++) {
      final posicionDesdeDerecha = parteEntera.length - indice;
      acumulador.write(parteEntera[indice]);
      if (posicionDesdeDerecha > 1 && posicionDesdeDerecha % 3 == 1) {
        acumulador.write(',');
      }
    }

    if (partes.length > 1) {
      acumulador.write('.${partes[1]}');
    }
    return acumulador.toString();
  }
}
