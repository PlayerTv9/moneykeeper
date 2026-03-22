import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'database.dart';

class Newtransationpage extends StatefulWidget {
    const Newtransationpage({super.key, required this.title});

    final String title;
    @override
  State<StatefulWidget> createState() => _newTransationPageState();
}

class _newTransationPageState extends State<Newtransationpage>{
  
  final db = Database.db;
  
  final nameController = TextEditingController();
  final descrController = TextEditingController();
  final impController = TextEditingController();
  final dateFormat = DateFormat("dd-MM-yyyy");
  DateTime? time = DateTime.now();
  String data =  DateTime.now().toIso8601String();
  type tipo = type.USCITA;

  Future<void> getTime()async{
    time = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(1900), lastDate: DateTime(2200));

    if(time != null){
      data = dateFormat.format(time!);
    }else{
      time = DateTime.now();
    }
    setState(() {

    });

  }

  Future<void> saveTransation()async{
    final t = Transazion(nameController.text, descrController.text, tipo, double.parse(impController.text), time ?? DateTime.now());
    await db.addATransation(t);
    final allT = await db.loadTransation();
    print(allT);


  }

  @override
  void dispose() {
    nameController.dispose();
    descrController.dispose();
    impController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(

      ),
      body: Center(

        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          spacing: 20,


          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Inserisci quì il nome"
              ),
            ),
            TextFormField(
              controller: descrController,
              decoration: InputDecoration(
                hintText: "Inserisci la descrizione"
              ),
            ),
            TextField(
              controller: impController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "Inserisci l'importo"
              ),

            ),
            DropdownMenu<type>(
              initialSelection: type.USCITA,
                dropdownMenuEntries: type.values.map((v){
                  return DropdownMenuEntry(value: v, label: v.name, style: MenuItemButton.styleFrom(
                    textStyle: const TextStyle(fontSize: 18),
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12)
                  ));
                }).toList(),
            onSelected: ((type? s){
              if(s != null){
                tipo = s;
              }else{
                  tipo = type.USCITA;
              }

            }),),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                InkWell(
                  child: Text(
                    data,
                    textAlign: TextAlign.center,

                  ),
                  onTap: getTime,

                ),
                IconButton(onPressed: getTime, icon: Icon(Icons.calendar_month), tooltip: "Imposta la data",)
              ],
            ),





          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(onPressed: saveTransation,
      tooltip: 'save',
      child: const Icon(Icons.save),),
    );

  }
}