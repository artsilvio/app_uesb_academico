// lib/teste_servico.dart
// Rotina PROVISÓRIA de teste do Marco 2.2 (camada de acesso a dados).
// Não substitui o main.dart: é um ponto de entrada separado, usado só para
// demonstrar o DatabaseService antes da interface gráfica do item 5.3.
// Execute com: flutter run -d chrome -t lib/teste_servico.dart

// Importa os componentes visuais Material para mostrar o resultado na tela.
import 'package:flutter/material.dart';
// Importa o núcleo do Firebase para inicializar os serviços.
import 'package:firebase_core/firebase_core.dart';
// Importa as configurações geradas pelo FlutterFire.
import 'firebase_options.dart';
// Importa a classe Aluno (Marco 2.1).
import 'models/aluno.dart';
// Importa o serviço que será testado (Marco 2.2).
import 'services/database_service.dart';

// Ponto de entrada provisório: inicializa o Firebase e abre a tela de teste.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const TesteServicoApp());
}

// Aplicativo mínimo que exibe a tela de teste.
class TesteServicoApp extends StatelessWidget {
  const TesteServicoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Teste DatabaseService',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const TelaTesteServico(),
    );
  }
}

// Tela que executa o teste ao abrir e mostra cada etapa em uma lista.
class TelaTesteServico extends StatefulWidget {
  const TelaTesteServico({super.key});

  @override
  State<TelaTesteServico> createState() => _TelaTesteServicoState();
}

class _TelaTesteServicoState extends State<TelaTesteServico> {
  // Mensagens exibidas na tela (e também no terminal).
  final List<String> _log = [];
  // Indica se o teste ainda está em andamento.
  bool _executando = true;

  @override
  void initState() {
    super.initState();
    _executarTeste();
  }

  // Registra uma mensagem na tela e no terminal.
  void _registrar(String mensagem) {
    debugPrint(mensagem);
    setState(() => _log.add(mensagem));
  }

  // Verifica se o erro recebido é o de matrícula duplicada.
  bool _ehDuplicidade(Object e) =>
      e is StateError || e.toString().contains('Já existe um aluno');

  // Roteiro do teste proposto pelo professor para o Marco 2.2.
  Future<void> _executarTeste() async {
    final servico = DatabaseService();
    final anoAtual = DateTime.now().year;

    // Singleton: duas chamadas devolvem o mesmo objeto.
    _registrar('0. Singleton: DatabaseService() devolve sempre a mesma '
        'instância? ${identical(servico, DatabaseService()) ? "SIM" : "NÃO"}');

    // 1. Criar um objeto Aluno.
    final aluno = Aluno(
      nome: 'Maria',
      id: 1234,
      anoLetivo: anoAtual,
      nota1: 8.0,
      nota2: 6.0,
    );
    _registrar('1. Objeto criado: ${aluno.nome}, matrícula ${aluno.id}, '
        'ano ${aluno.ano}, média ${aluno.media.toStringAsFixed(1)}');

    // 2. Enviar o objeto para salvarAluno().
    try {
      await servico.salvarAluno(aluno);
      _registrar('2. salvarAluno(): aluno 1234 gravado na coleção "alunos".');
    } catch (e) {
      if (_ehDuplicidade(e)) {
        _registrar('2. salvarAluno(): a matrícula 1234 já existia no banco. '
            'Apague o documento 1234 no Firebase Console para refazer o teste '
            'do zero.');
      } else {
        _registrar('2. Erro ao gravar: $e');
      }
    }

    // 3. Consultar os registros com listarAlunos().
    try {
      final lista = await servico.listarAlunos();
      _registrar('3. listarAlunos(): ${lista.length} aluno(s) retornado(s):');
      for (final a in lista) {
        _registrar('   - Matrícula ${a.id} | ${a.nome} | ano ${a.ano} | '
            'notas ${a.nota1} e ${a.nota2} | média ${a.media.toStringAsFixed(1)}');
      }
      // 4. Mostrar que o aluno cadastrado aparece na lista.
      final encontrado = lista.any((a) => a.id == 1234);
      _registrar('4. O aluno 1234 aparece na lista? '
          '${encontrado ? "SIM" : "NÃO"}');
    } catch (e) {
      _registrar('3. Erro ao listar: $e');
    }

    // 5. Tentar cadastrar novamente a mesma matrícula.
    try {
      await servico.salvarAluno(
        Aluno(
          nome: 'Maria Duplicada',
          id: 1234,
          anoLetivo: anoAtual,
          nota1: 5.0,
          nota2: 5.0,
        ),
      );
      _registrar('5. FALHA: a matrícula duplicada foi aceita.');
    } catch (e) {
      if (_ehDuplicidade(e)) {
        _registrar('5. Nova gravação da matrícula 1234 BLOQUEADA pela '
            'transação: Já existe um aluno com essa matrícula.');
      } else {
        _registrar('5. Erro inesperado: $e');
      }
    }

    _registrar('=== Fim do teste. Confira a coleção "alunos" no Firebase '
        'Console. ===');
    setState(() => _executando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teste do DatabaseService – Marco 2.2'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_executando) const LinearProgressIndicator(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _log.length,
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: SelectableText(
                  _log[i],
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
