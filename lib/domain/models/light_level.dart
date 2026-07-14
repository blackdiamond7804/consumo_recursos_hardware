enum LightStatus { oscuro, normal, muyIluminado }

class LightLevel {
  final double lux;

  LightLevel(this.lux);

  LightStatus get status {
    if (lux < 20) {
      return LightStatus.oscuro;
    } else if (lux <= 1000) {
      return LightStatus.normal;
    } else {
      return LightStatus.muyIluminado;
    }
  }

  String get statusText {
    switch (status) {
      case LightStatus.oscuro:
        return 'Oscuro';
      case LightStatus.normal:
        return 'Normal';
      case LightStatus.muyIluminado:
        return 'Muy iluminado';
    }
  }

  String get recommendation {
    switch (status) {
      case LightStatus.oscuro:
        return 'Ambiente muy oscuro. Se recomienda encender una luz.';
      case LightStatus.normal:
        return '✓ Ambiente adecuado';
      case LightStatus.muyIluminado:
        return 'Ambiente muy iluminado. Se recomienda reducir la luz ambiental.';
    }
  }
}
