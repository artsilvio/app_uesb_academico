import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/aluno.dart';

// Serviço que concentra o acesso ao banco, separando persistência da interface.
class DatabaseService {
  // Singleton: uma única instância do serviço durante a execução.
  static final DatabaseService _instancia = DatabaseService._interno();

  // Instância padrão do Firestore (inicializado antes, no Firebase.initializeApp).
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Construtor privado: impede criar instâncias fora desta classe.
  DatabaseService._interno();

  // O factory sempre devolve a mesma instância criada acima.
  factory DatabaseService() => _instancia;

  // Referência à coleção 'alunos'; cada documento é um Map<String, dynamic>.
  CollectionReference<Map<String, dynamic>> get _alunosRef =>
      _firestore.collection('alunos');

  // Versão inicial: grava o aluno usando a matrícula como ID do documento.
  // Ainda sem verificação de duplicidade nem tratamento de erros
  Future<void> salvarAluno(Aluno aluno) async {
    await _alunosRef.doc(aluno.id.toString()).set(aluno.toMap());
  }

  // Consulta a coleção e devolve uma lista de objetos Aluno.
  // get() busca os documentos existentes agora; não mantém escuta em tempo real.
  Future<List<Aluno>> listarAlunos() async {
    final consulta = await _alunosRef.get();
    return consulta.docs.map((doc) => Aluno.fromMap(doc.data())).toList();
  }
}