# People List - Flutter App

Um aplicativo Flutter que consome informações de pessoas através da API pública [RandomUser.me](https://randomuser.me/api/) seguindo o padrão MVVM com ChangeNotifier e Dio como cliente HTTP.

## 🎯 Funcionalidades

### ✅ Tela Inicial (HomeView)
- ✅ Requisições automáticas à API a cada 5 segundos usando Ticker
- ✅ Lista de pessoas com informações básicas (nome, email, foto, localização)
- ✅ Cada item é clicável e leva à tela de detalhes
- ✅ Botão com ícone de banco de dados para acessar usuários salvos
- ✅ Botão para buscar usuário imediatamente
- ✅ Persistência automática de todos os usuários obtidos

### ✅ Tela de Detalhes (DetailsView)
- ✅ Exibe todas as informações da pessoa selecionada
- ✅ Informações organizadas em grupos (pessoais, localização, contato, login, etc.)
- ✅ Botão para salvar/remover usuário da persistência
- ✅ Ações refletem imediatamente no repositório local

### ✅ Tela de Usuários Salvos (SavedUsersView)
- ✅ Lista com todos os usuários persistidos
- ✅ Acesso ao detalhe de cada pessoa
- ✅ Remoção de usuários da persistência
- ✅ Opção para limpar todos os usuários salvos
- ✅ Atualização automática quando usuários são removidos

## 🏗️ Arquitetura

O projeto segue o padrão **MVVM (Model-View-ViewModel)** com **Repository Strategy**:

```
lib/
├── core/
│   ├── models/
│   │   ├── user_model.dart          # Modelo de dados com JSON serialization
│   │   └── user_model.g.dart        # Arquivo gerado automaticamente
│   ├── repository/
│   │   └── user_repository.dart     # Camada de repositório para persistência
│   ├── services/
│   │   └── api_service.dart         # Cliente HTTP usando Dio
│   └── utils/
│       └── ticker_service.dart      # Serviço para requisições automáticas
├── features/
│   ├── home/
│   │   ├── view/
│   │   │   └── home_view.dart       # Tela inicial
│   │   ├── viewmodel/
│   │   │   └── home_viewmodel.dart  # ViewModel com ChangeNotifier
│   │   └── widgets/
│   │       └── user_list_item.dart  # Widget para item da lista
│   ├── details/
│   │   ├── view/
│   │   │   └── details_view.dart    # Tela de detalhes
│   │   └── viewmodel/
│   │       └── details_viewmodel.dart # ViewModel para detalhes
│   └── saved_users/
│       ├── view/
│       │   └── saved_users_view.dart # Tela de usuários salvos
│       └── viewmodel/
│           └── saved_users_viewmodel.dart # ViewModel para usuários salvos
└── main.dart                        # Configuração do app com Provider
```

## 🛠️ Tecnologias Utilizadas

- **Flutter** - Framework de desenvolvimento
- **Provider** - Gerenciamento de estado com ChangeNotifier
- **Dio** - Cliente HTTP para requisições à API
- **SharedPreferences** - Persistência local de dados
- **JSON Serialization** - Conversão automática de JSON para objetos Dart
- **Ticker** - Para requisições automáticas a cada 5 segundos

## 📦 Dependências

```yaml
dependencies:
  flutter:
    sdk: flutter
  dio: ^5.4.0
  shared_preferences: ^2.2.2
  provider: ^6.1.1
  json_annotation: ^4.8.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  json_serializable: ^6.7.1
  build_runner: ^2.4.7
```

## 🚀 Como Executar

1. **Clone o repositório**
   ```bash
   git clone <url-do-repositorio>
   cd people_list
   ```

2. **Instale as dependências**
   ```bash
   flutter pub get
   ```

3. **Gere os arquivos de serialização JSON**
   ```bash
   dart run build_runner build
   ```

4. **Execute o aplicativo**
   ```bash
   flutter run
   ```

## 🔧 Requisitos Técnicos Atendidos

| Requisito | Status | Implementação |
|-----------|--------|---------------|
| 🧱 Orientação a Objetos (OO) | ✅ | Classes e abstrações implementadas |
| 📦 Parse do JSON | ✅ | UserModel com json_serializable |
| 💾 Persistência | ✅ | SharedPreferences para dados locais |
| 🧩 MVVM | ✅ | Separação clara entre View, ViewModel e Model |
| 🧭 Repository Strategy | ✅ | UserRepository abstrai origem dos dados |
| 🔄 Controle de Estado | ✅ | Provider com ChangeNotifier |
| ⏱️ Ticker | ✅ | TickerService para requisições automáticas |

## 📱 Funcionalidades Implementadas

### Fluxo Principal
1. **HomeViewModel** chama `UserRepository.getRandomUser()`
2. **UserRepository** usa `ApiService` → faz `GET /api/`
3. Resposta JSON → `UserModel.fromJson()`
4. **UserRepository** salva no local storage
5. **HomeView** exibe a lista atualizada
6. **Ticker** repete o processo a cada 5 segundos

### Persistência
- Todos os usuários obtidos da API são automaticamente persistidos
- Usuários podem ser salvos/removidos individualmente
- Dados persistem entre sessões do aplicativo
- Interface para gerenciar usuários salvos

### Interface
- Design moderno com Material Design 3
- Navegação intuitiva entre telas
- Feedback visual para ações do usuário
- Tratamento de erros com mensagens informativas

## 🎨 Interface

- **Material Design 3** com tema personalizado
- **Cards** para organização das informações
- **Listas** com pull-to-refresh
- **Indicadores visuais** para status do ticker
- **SnackBars** para feedback de ações
- **Dialogs** para confirmações importantes

## 📊 Estrutura de Dados

O modelo `UserModel` mapeia completamente a estrutura da API RandomUser.me:

- **Informações pessoais**: nome, gênero, idade, data de nascimento
- **Localização**: endereço completo, coordenadas, fuso horário
- **Contato**: telefone, celular, email
- **Login**: username, senha, hashes de segurança
- **Fotos**: thumbnail, medium, large
- **Metadados**: nacionalidade, ID, UUID

## 🔍 Logs e Debug

O aplicativo inclui logs detalhados para:
- Requisições HTTP (via Dio interceptor)
- Operações do TickerService
- Persistência de dados
- Erros e exceções

## 📝 Notas de Desenvolvimento

- **Ticker vs Timer**: Utilizado Ticker conforme especificado no desafio
- **ChangeNotifier**: Implementado para reatividade da UI
- **Repository Pattern**: Abstração completa da fonte de dados
- **Error Handling**: Tratamento robusto de erros em todas as camadas
- **Null Safety**: Código totalmente compatível com null safety do Dart

## 🎯 Próximos Passos (Melhorias Futuras)

- [ ] Implementar cache inteligente
- [ ] Adicionar filtros e busca
- [ ] Implementar paginação
- [ ] Adicionar testes unitários
- [ ] Implementar tema escuro
- [ ] Adicionar animações
- [ ] Implementar offline mode

---

**Desenvolvido seguindo as especificações do desafio técnico para desenvolvedor(a) Flutter.**