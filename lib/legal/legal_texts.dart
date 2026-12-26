/// Textos legales mostrados en la app.
///
/// Antes de publicar en tiendas: completar [responsable] y [contacto], y alojar
/// estos mismos textos en una URL pública (Google Play y App Store la exigen).
const responsable = 'el desarrollador de B-tácora';
const contacto =
    'el medio de contacto publicado en la página desde la que obtuviste la app';
const fechaActualizacion = '26 de diciembre de 2026';

typedef Seccion = ({String titulo, String cuerpo});

const privacidad = <Seccion>[
  (
    titulo: 'Resumen',
    cuerpo:
        'B-tácora funciona en tu dispositivo. No tiene cuentas, publicidad ni '
        'analíticas, y no envía tus datos a servidores del desarrollador.',
  ),
  (
    titulo: 'Responsable',
    cuerpo: 'El responsable es $responsable. Contacto: $contacto.',
  ),
  (
    titulo: 'Qué datos se guardan',
    cuerpo:
        'Los que tú escribes: hábitos y su cumplimiento, tareas, notas del día, '
        'nivel de energía, hora de despertar y preferencias de notificación. '
        'Las notas y la energía pueden revelar información sobre tu estado de '
        'ánimo o salud: escribe solo lo que quieras conservar.',
  ),
  (
    titulo: 'Para qué se usan',
    cuerpo:
        'Solo para mostrarte tu seguimiento, calcular rachas y programar '
        'recordatorios locales.',
  ),
  (
    titulo: 'Permisos',
    cuerpo:
        'Notificaciones y alarmas, para los recordatorios, y reinicio del '
        'dispositivo, para volver a programarlos. El texto de un recordatorio '
        'puede verse en la pantalla bloqueada según tu configuración.',
  ),
  (
    titulo: 'Exportar, importar y copias del sistema',
    cuerpo:
        'Al exportar se crea un archivo JSON sin cifrar y tú decides dónde '
        'enviarlo; lo que hagas con él queda sujeto a las políticas de ese '
        'servicio. Al importar, la app solo lee el archivo que elijas. Además, '
        'tu sistema operativo puede incluir los datos de la app en sus copias '
        'de seguridad (por ejemplo, Google o iCloud) según tus ajustes.',
  ),
  (
    titulo: 'Conservación y tus derechos',
    cuerpo:
        'Los datos permanecen hasta que los borres, borres los datos de la app '
        'o la desinstales. Puedes consultarlos, corregirlos, eliminarlos y '
        'llevártelos con la exportación. Como no tenemos copia, no podemos '
        'recuperarlos por ti.',
  ),
  (
    titulo: 'Menores',
    cuerpo:
        'La app no está dirigida a menores de 13 años y no recopila datos de '
        'nadie en servidores.',
  ),
  (
    titulo: 'Cambios',
    cuerpo:
        'Si una versión futura cambia cómo se tratan los datos, se actualizará '
        'este texto antes de aplicarlo.',
  ),
];

const terminos = <Seccion>[
  (
    titulo: 'Aceptación',
    cuerpo:
        'Al usar B-tácora aceptas estos términos. Si no estás de acuerdo, no '
        'uses la app.',
  ),
  (
    titulo: 'Qué es B-tácora',
    cuerpo:
        'Una herramienta personal para registrar hábitos, tareas y notas. Se '
        'te concede un permiso personal, no exclusivo e intransferible para '
        'usarla.',
  ),
  (
    titulo: 'No es consejo médico ni psicológico',
    cuerpo:
        'B-tácora no diagnostica ni trata nada y sus mensajes no sustituyen a '
        'un profesional. Si atraviesas una crisis o piensas en hacerte daño, '
        'contacta de inmediato a los servicios de emergencia de tu país o a un '
        'profesional de salud.',
  ),
  (
    titulo: 'Tus datos y respaldos',
    cuerpo:
        'Tu contenido es tuyo. Eres responsable de proteger tu dispositivo y '
        'de hacer respaldos. Importar un respaldo reemplaza los datos actuales.',
  ),
  (
    titulo: 'Recordatorios',
    cuerpo:
        'Las notificaciones dependen del sistema operativo, el ahorro de '
        'batería y los permisos. Pueden retrasarse o no llegar: no dependas de '
        'ellas para asuntos críticos como tomar medicamentos.',
  ),
  (
    titulo: 'Garantías y responsabilidad',
    cuerpo:
        'La app se ofrece "tal cual". En la medida que permita la ley, '
        '$responsable no responde por pérdida de datos, recordatorios no '
        'entregados ni daños indirectos. Nada de esto limita los derechos que '
        'la ley te reconoce como consumidor.',
  ),
  (
    titulo: 'Cambios y ley aplicable',
    cuerpo:
        'Estos términos pueden actualizarse con nuevas versiones de la app. Se '
        'rigen por las leyes aplicables en tu lugar de residencia. Contacto: '
        '$contacto.',
  ),
];
