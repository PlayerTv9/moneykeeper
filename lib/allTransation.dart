import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import 'database.dart';

class Alltransation extends StatefulWidget{
  const Alltransation({super.key, required this.title});
  final String title;

  @override
  State<StatefulWidget> createState() => _AllTransitionState();
}

class _AllTransitionState extends State<Alltransation>{
  final db = Database.db;


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    db.load();

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(child:
            StreamBuilder(stream: db.transationStream, 
                initialData: const[],
                builder: (context, snapshot){
                  if(snapshot.hasError){return Text("Error: ${snapshot.error}");}
                  else{
                    final items = snapshot.data!;
                    return ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, i){
                        return Slidable(
                          key: ValueKey(i),
                            child: ListTile(
                              title: Text(items[i].nome),
                              subtitle: Text("${items[i].descrizione}\nImporto: ${items[i].importo}\nData: ${items[i].immissione}"),
                            ),
                        startActionPane: ActionPane(motion: const DrawerMotion(), children:[
                          SlidableAction(onPressed: (c)=>db.deleteATransation(i), backgroundColor: Colors.redAccent,icon: Icons.delete,label: "Elimina",)
                        ]),);

                      },
                    );
                  }
                }))
          ],
        ),
      ),
    );


  }
}