import '../../core/patterns/result.dart';
import '../../domain/models/avaliacao_model.dart';
import '../services/firestore_service.dart';

class AvaliacaoRepository {
  final FirestoreService _service;
  AvaliacaoRepository(this._service);

  Future<Result<void>> avaliar(AvaliacaoModel avaliacao) async {
    final erro = avaliacao.validar();
    if (erro != null) return Failure(erro);
    try {
      await _service.salvarAvaliacao(avaliacao.avaliadorUid, avaliacao.pessoaId, avaliacao.toJson());
      return const Success<void>(null);
    } catch (e) { return Failure('Erro ao salvar avaliação: $e'); }
  }
  Future<Result<AvaliacaoModel?>> consultar(String avaliadorUid, String pessoaId) async {
    try {
      final item = await _service.buscarAvaliacao(avaliadorUid, pessoaId);
      return Success(item == null ? null : AvaliacaoModel.fromJson(item));
    } catch (e) { return Failure('Erro ao consultar avaliação: $e'); }
  }
}
