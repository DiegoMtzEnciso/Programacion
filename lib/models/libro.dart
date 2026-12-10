class Libro {
  static const clasificaciones = [
    'General',
    'Infantil',
    'Juvenil',
    'Académica',
    'Novela',
    'Ciencia',
  ];

  final int? id;
  final String titulo;
  final String autor;
  final String editorial;
  final String clasificacion;
  final String fechaEdicion; // yyyy-MM-dd

  Libro({
    this.id,
    required this.titulo,
    required this.autor,
    required this.editorial,
    required this.clasificacion,
    required this.fechaEdicion,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'titulo': titulo,
        'autor': autor,
        'editorial': editorial,
        'clasificacion': clasificacion,
        'fechaEdicion': fechaEdicion,
      };

  factory Libro.fromMap(Map<String, dynamic> map) => Libro(
        id: map['id'] as int?,
        titulo: map['titulo'] as String,
        autor: map['autor'] as String,
        editorial: map['editorial'] as String,
        clasificacion: map['clasificacion'] as String,
        fechaEdicion: map['fechaEdicion'] as String,
      );

  // El JSON de ejemplo usa las mismas llaves que la tabla.
  factory Libro.fromJson(Map<String, dynamic> json) => Libro.fromMap(json);
}
