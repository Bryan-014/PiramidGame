# Foto de perfil

O app usa `ProfilePhotoStorage` para manter a lógica de gerenciamento independente do backend.
Por padrão, `LocalProfilePhotoStorage` grava a foto no diretório persistente do app, identificada
pelo UID do Firebase Auth. A imagem permanece após logout e novo login no mesmo dispositivo.
Ao remover a foto personalizada, a interface volta a usar `User.photoURL` (Google), quando
disponível, e depois o avatar padrão. Fotos do Google são exibidas diretamente, sem cópia local.

Para trocar o armazenamento, injete outra implementação de `ProfilePhotoStorage` no
`ProfilePhotoManager`. `FirebaseProfilePhotoStorage` está disponível em
`lib/data/services/firebase_profile_photo_storage.dart`, mas não é instanciada pelo app. Ela
requer Firebase Storage configurado e pode gerar custos. Antes de usá-la, publique regras que
limitem leitura e escrita ao UID autenticado; `storage.rules.example` contém um exemplo.
Mantenha `LocalProfilePhotoStorage` para o modo sem custos de Storage. A implementação local usa
arquivos e diretório de suporte do sistema e destina-se às plataformas móveis e desktop; a versão
web precisa de um backend de persistência próprio.

Seleção aceita JPG, PNG e WebP até 10 MB. Nenhuma credencial ou configuração de Storage adicional
foi incluída.
