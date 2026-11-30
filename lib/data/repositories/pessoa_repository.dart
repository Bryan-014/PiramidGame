import '../../core/patterns/result.dart';
import '../../domain/models/pessoa_model.dart';
import '../services/firestore_service.dart';

class PessoaRepository {
  final FirestoreService _service;
  PessoaRepository(this._service);

  Future<Result<List<PessoaModel>>> listar() async {
    try {
      final items = await _service.listar(FirestoreService.pessoasCollection);
      return Success(items.map(PessoaModel.fromJson).toList());
    } catch (e) { return Failure('Erro ao listar pessoas: $e'); }
  }
  Future<Result<PessoaModel?>> buscar(String id) async {
    try {
      final item = await _service.buscar(FirestoreService.pessoasCollection, id);
      return Success(item == null ? null : PessoaModel.fromJson(item));
    } catch (e) { return Failure('Erro ao buscar pessoa: $e'); }
  }
  Future<Result<void>> cadastrar(PessoaModel pessoa) async {
    try { await _service.criar(FirestoreService.pessoasCollection, pessoa.toJson()); return const Success<void>(null); }
    catch (e) { return Failure('Erro ao cadastrar pessoa: $e'); }
  }
  Future<Result<void>> alterar(PessoaModel pessoa) async {
    try { await _service.atualizar(FirestoreService.pessoasCollection, pessoa.id, pessoa.toJson()); return const Success<void>(null); }
    catch (e) { return Failure('Erro ao alterar pessoa: $e'); }
  }
  Future<Result<void>> remover(String id) async {
    try { await _service.remover(FirestoreService.pessoasCollection, id); return const Success<void>(null); }
    catch (e) { return Failure('Erro ao remover pessoa: $e'); }
  }
}
