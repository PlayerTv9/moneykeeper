import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'newTransationPage.dart';
import 'database.dart';
import 'allTransation.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(

        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Money Keeper!'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final db = Database.db;

  List<BarChartGroupData> barData = [];
  List<Transazion> transaction = [];

  Map<String, DateTime> options = Map();
  
 

  Map<String, DateTime> setOptions(){
    final now = DateTime.now();
    return{
      'Settimana': DateTime(now.year, now.month, now.day).subtract(Duration(days: 7)),
      'Mese': DateTime(now.year, now.month),
      '3 Mesi': now.subtract(Duration(days: 90)),
      '6 mesi': now.subtract(Duration(days: 180)),
      'Da inizio anno': DateTime(now.year),
      'Anno': now.subtract(Duration(days: 365)),
      '2 anni':  now.subtract(Duration(days: 730)),
      '5 anni':  now.subtract(Duration(days: 1825)),
      'Tutte': DateTime(1900)
      
    };
  }

  Future<List<Transazion>> filtredMonth(List<Transazion> data, DateTime d) async {
 
    
    final f = data.where((t){
      return t.immissione.isAfter(d) || t.immissione.isAtSameMomentAs(d);
    }).toList();
    return f;
  }

  Future<void> getBarData(DateTime d) async{
    final data = await db.loadTransation();
    data.sort((a, b)=>a.immissione.compareTo(b.immissione));

    final f = await filtredMonth(data, d);


    List<Transazion> s = [];
    if (f.isNotEmpty) {
      s.add(f[0]);
    }
    //int j = 0;
    for(int i = 1; i<f.length;i++){
        if(s.last.immissione.isAtSameMomentAs(f[i].immissione)){
          s.last.importo+=f[i].importo;
        }else{
          s.add(f[i]);
        }
    }

    setState(() {
      transaction = s;
      barData =  List.generate(s.length, (i){
        final p = s[i];
        final color = p.tipo==type.USCITA ? Colors.red : Colors.green;
        return BarChartGroupData(x:i, barRods: [BarChartRodData(toY: p.importo, width: 18, color: color)]);
      });
    });

  }

  @override
  void initState() {

    super.initState();
    
    options = setOptions();
    getBarData(options['Mese'] ?? DateTime(DateTime.now().year, DateTime.now().month));

  }
  @override
  Widget build(BuildContext context) {
    void hadleClick(int item)async{
      switch(item){
        case 0:
          await Navigator.push(context, MaterialPageRoute(builder: (c)=>Alltransation(title: "Tutte le transazioni")));
          break;


      }
    }
    return Scaffold(
      appBar: AppBar(

        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          PopupMenuButton<int>(
            onSelected: (item)=>hadleClick(item),
            itemBuilder: (context)=>[
              PopupMenuItem<int>(value: 0,child: const Text("Visualizza tutte le transazioni"))
            ],
          )
        ],

        title: Text(widget.title),
      ),
      body: SingleChildScrollView(

        child: Column(

          mainAxisAlignment: .start,
          children: [
          
            Padding(
              
              padding: EdgeInsets.all(20),
              child: DropdownMenu<DateTime>(
                  initialSelection: options.values.first,
                  dropdownMenuEntries: options.entries.map((Entry){
                    return DropdownMenuEntry(value: Entry.value, label: Entry.key);
                  }).toList(),
              onSelected: (DateTime? t){
                    getBarData(t ?? DateTime(DateTime.now().year, DateTime.now().month));
              },),
            ),

            SizedBox(
              height: 200,
              child: BarChart(
                  BarChartData(
                    barGroups: barData,
                    titlesData: FlTitlesData(
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta){
                            if(value.toInt() >= transaction.length){
                              return const Text("");
                            }
                            final data = transaction[value.toInt()].immissione;
                            return Text("${data.day}/${data.month}");
                          }
                        )
                      )
                    )
                  )
              ),
            )


          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: ()async{
          await Navigator.push(context, MaterialPageRoute(builder: (c)=>Newtransationpage(title: "nuova transazione")));
        },
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
