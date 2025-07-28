import 'package:expensemanagerapp/add_expense_notifier.dart';
import 'package:expensemanagerapp/add_task_page.dart';
// import 'package:expensemanagerapp/expense_tasks.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';


class HomePage extends HookConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context,WidgetRef ref) {
    final tasks = ref.watch(addExpenseNotifierProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        title: Text(
          'Task',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),

      body: tasks.when(
        data: (tasks){
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.purple.shade100,
              child: Row(
                children: [
                  const Expanded(child: Text("Title",style: TextStyle(fontWeight: FontWeight.bold),),),
                  const Expanded(child: Text("Amount",style: TextStyle(fontWeight: FontWeight.bold),)),
                  const Expanded(child: Text("Category",style: TextStyle(fontWeight: FontWeight.bold),)),
                  Text("Actions", style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const Divider(height: 0,),
        Expanded(
          child: ListView.builder(
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            // final formattedDate = DateFormat('dd MMM yyyy').format(task.createdAt.toDate());

            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                // crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(task.title)),
                  Expanded(child: Text("₹${task.amount}")),
                  Expanded(child: Text(task.category)),
                  // Expanded(child: Text(formattedDate)), 

                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(onPressed: (){
                        Navigator.push(
                          context, MaterialPageRoute(
                            builder: (context) => AddTaskPage(
                              task: task,
                              isEdit: true,
                            )));
                      }, icon: Icon(Icons.edit,color: Colors.blue,)),

                      IconButton(onPressed: (){
                        ref.read(addExpenseNotifierProvider.notifier)
                        .deleteTask(context: context, task: task);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Taskdeleted'))
                        );
                      }, icon: Icon(Icons.delete,color: Colors.red,)),

                    ],
                  )
                ],
              ),
            );
          },
          ),
        )
      ]);
        },
        error: (e, s) {
          print('Error $e \n $s');
          return const Text('Error occured');
        },
        loading: () => const CircularProgressIndicator(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddTaskPage(),
            ),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }
}