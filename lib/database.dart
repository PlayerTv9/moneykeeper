
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:path_provider/path_provider.dart';

enum type{
  USCITA,
  ENTRATA
}

class Transazion{
  late String nome;
  late String descrizione;
  late type tipo;
  late double importo;
  late DateTime immissione;
  Transazion(this.nome, this.descrizione,this.tipo, this.importo, this.immissione);


  Map<String, dynamic> toJson(){
    return {
      'nome': nome,
      'descr': descrizione,
      'tipo': tipo.name,
      'immissione': immissione.toIso8601String(),
      'importo': importo

    };
  }

  factory Transazion.fromJson(Map<String, dynamic> json){
    return Transazion(json['nome']  as String,json['descr'] as String,
        type.values.firstWhere(
            (t)=>t.name==json['tipo'] as String,
          orElse: ()=>type.USCITA
        ),json['importo'] as double, DateTime.parse(json['immissione'] as String));
  }

  @override
  String toString() {
    // TODO: implement toString
    return "[Nome: $nome\nDescrzione: $descrizione\nImporto: $importo\nTipo: ${tipo.name}\nData: ${immissione.toIso8601String()}]";
  }

}

class Database {
  Database._();
  static final Database db = Database._();

  factory Database(){
    return db;
  }

  final StreamController<List<Transazion>> _controller = StreamController<List<Transazion>>.broadcast();
  Stream<List<Transazion>> get transationStream => _controller.stream;

  Future<void> load() async{
    final data = await loadTransation();
    _controller.add(data);
  }

  Future<List<Transazion>> loadTransation() async{
    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/transation.json");
    if(!await file.exists())return[];

    final content = await file.readAsString();
    final List<dynamic> jsonList = jsonDecode(content);
    return jsonList.map((e)=>Transazion.fromJson(e)).toList();

  }
  Future<File> saveTransation(List<Transazion> T)async{
    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/transation.json");

    final jsonList = T.map((t)=>t.toJson()).toList();
    return file.writeAsString(jsonEncode(jsonList));
  }
  Future<void> addATransation(Transazion t) async{
    final data = await loadTransation();
    data.add(t);
    await saveTransation(data);
    load();
  }
  Future<void> deleteATransation(int i) async{
    final data = await loadTransation();
    data.removeAt(i);
    await saveTransation(data);
    load();
  }
}