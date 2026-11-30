import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/student_model.dart';

class StudentService {
  final FirebaseFirestore _db;
  StudentService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _students =>
      _db.collection('students');

  Future<List<Student>> loadAll() async {
    final snapshot = await _students.get();
    return snapshot.docs.map((doc) => Student.fromJson({
      ...doc.data(), 'id': doc.id,
    })).toList(growable: false);
  }

  Future<bool> saveAll(List<Student> students) async {
    final existing = await _students.get();
    final ids = students.map((s) => s.id).toSet();
    if (students.any((s) => s.id.isEmpty) || ids.length != students.length) {
      throw ArgumentError('IDs de alunos inválidos ou duplicados.');
    }
    
    final operations = <void Function(WriteBatch)>[];
    for (final student in students) {
      operations.add((batch) => batch.set(_students.doc(student.id), student.toJson()));
    }
    for (final doc in existing.docs) {
      if (!ids.contains(doc.id)) {
        operations.add((batch) => batch.delete(doc.reference));
      }
    }
    for (var i = 0; i < operations.length; i += 400) {
      final batch = _db.batch();
      for (final op in operations.skip(i).take(400)) {
        op(batch);
      }
      await batch.commit();
    }
    return true;
  }

  Future<List<Student>> buscarTodos() => loadAll();
  Future<bool> salvar(List<Student> students) => saveAll(students);
}
