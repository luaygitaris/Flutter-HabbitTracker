import 'package:flutter/material.dart';
import 'package:habbit_tracker/components/my_drawer.dart';
import 'package:habbit_tracker/components/my_habbit_tile.dart';
import 'package:habbit_tracker/components/my_heat_map.dart';
import 'package:habbit_tracker/database/habbit_database.dart';
import 'package:habbit_tracker/models/habbit.dart';
import 'package:habbit_tracker/utils/habbit_util.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  @override
  void initState() {
    Provider.of<HabbitDatabase>(context, listen: false).readHabbits();
    
    super.initState();
  }



  final TextEditingController textController = TextEditingController();

  void createNewHabbit() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: TextField(
          controller: textController,
          decoration: const InputDecoration(
            hintText: "Create a new habbit"
          ),
        ),
        actions: [
          // save button
          MaterialButton(onPressed: () {
            // get the habbit name
            String newHabbitName = textController.text;

            // save to db
            context.read<HabbitDatabase>().addHabbit(newHabbitName);

            // pop box
            Navigator.pop(context);

            // clean controller
            textController.clear();
          },
          child: const Text('Save'),
          ),

          // Cancel button
          MaterialButton(onPressed: () {
            Navigator.pop(context);
            textController.clear();
          },
          child: const Text('Cancel'),
          )
        ],
      )
    );
  }

  void checkHabbitOnOff(bool? value, Habbit habbit) {
    if (value != null) {
      context.read<HabbitDatabase>().updateHabbitCompletion(habbit.id, value);
    }
  }

  void editHabbitBox(Habbit habbit) {
    textController.text = habbit.name;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: TextField(
          controller: textController,
        ),
        actions: [
          MaterialButton(onPressed: () {
            // get the habbit name
            String newHabbitName = textController.text;

            // save to db
            context.read<HabbitDatabase>().updateHabbitName(habbit.id, newHabbitName);

            // pop box
            Navigator.pop(context);

            // clean controller
            textController.clear();
          },
          child: const Text('Save'),
          ),

          // Cancel button
          MaterialButton(onPressed: () {
            Navigator.pop(context);
            textController.clear();
          },
          child: const Text('Cancel'),
          )
        ],
      )
    );
  }
  void deleteHabbitBox(Habbit habbit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Are you sure you want to delete?"),
        actions: [
          MaterialButton(onPressed: () {

            // save to db
            context.read<HabbitDatabase>().deletehabbit(habbit.id);

            // pop box
            Navigator.pop(context);
          },
          child: const Text('Delete'),
          ),

          // Cancel button
          MaterialButton(onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onPrimary,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.tertiary,
      ),
      drawer: MyDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: createNewHabbit,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.tertiary,
        child: const Icon(Icons.add),
      ),
      body: ListView(
        children: [
          _buildHeatMap(),


          _builHabbitList(),
        ],
      ),
    );
  }

  Widget _buildHeatMap() {
    final habbitDatabase = context.watch<HabbitDatabase>();

    List<Habbit> currentHabbits = habbitDatabase.currentHabbits;

    return FutureBuilder<DateTime?>(
      future: habbitDatabase.getFirstlaunchDate(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return MyHeatMap(
            startDate: snapshot.data!,
            datasets: prepHeatMapDataset(currentHabbits)
          );
        } else {
          return Container();
        }
      }
    ); 
  }

  Widget _builHabbitList() {
    final habbitDatabase = context.watch<HabbitDatabase>();

    List<Habbit> currentHabbits = habbitDatabase.currentHabbits;

    return ListView.builder(
      itemCount: currentHabbits.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final habbit = currentHabbits[index];

        bool isCompletedToday = isHabbitCompletedToday(habbit.completedDays);

        return MyHabbitTile(
          text: habbit.name,
          isCompleted: isCompletedToday,
          onChanged: (value) => checkHabbitOnOff(value, habbit),
          editHabbit: (context) => editHabbitBox(habbit),
          deleteHabbit: (context) => deleteHabbitBox(habbit),
        );
      },
    );
  }
}