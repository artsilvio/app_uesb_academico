// ignore_for_file: avoid_print
import 'package:app_uesb_academico/models/aluno.dart';

void main() {
  print('=== DEMONSTRAÇÃO DA CLASSE ALUNO ===');

  // 1. Criar objeto
  final aluno = Aluno(
    nome: 'Maria',
    id: 1234,
    anoLetivo: DateTime.now().year,
    nota1: 8.0,
    nota2: 6.0,
  );

  print('\n1. DADOS DO ALUNO');
  print('Nome: ${aluno.nome}');
  print('Matrícula: ${aluno.id}');
  print('Ano letivo: ${aluno.ano}');
  print('Nota 1: ${aluno.nota1}');
  print('Nota 2: ${aluno.nota2}');

  // 2. Consultar média
  print('\n2. MÉDIA');
  print('Média: ${aluno.media}');

  // 3. Converter para Map
  print('\n3. CONVERSÃO PARA MAP');
  final dados = aluno.toMap();
  print(dados);

  // 4. Reconstruir objeto
  print('\n4. RECONSTRUÇÃO DO OBJETO');
  final alunoReconstruido = Aluno.fromMap(dados);
  print('Nome: ${alunoReconstruido.nome}');
  print('Matrícula: ${alunoReconstruido.id}');
  print('Média: ${alunoReconstruido.media}');

  // 5. Testar matrícula inválida
  print('\n5. TESTE DE MATRÍCULA INVÁLIDA');
  try {
    Aluno(nome: 'João', id: 0, anoLetivo: DateTime.now().year);
  } on ArgumentError catch (e) {
    print('Validação funcionando: ${e.message}');
  }

  // 6. Testar ano letivo inválido
  print('\n6. TESTE DE ANO LETIVO INVÁLIDO');
  try {
    Aluno(nome: 'Pedro', id: 1235, anoLetivo: 2019);
  } on ArgumentError catch (e) {
    print('Validação funcionando: ${e.message}');
  }

  print('\n=== FIM DA DEMONSTRAÇÃO ===');
}
