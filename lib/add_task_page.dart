import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expensemanagerapp/add_expense_notifier.dart';
import 'package:expensemanagerapp/expense_tasks.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class AddTaskPage extends HookConsumerWidget {
  final ExpenseTasks? task;
  final bool isEdit;
 const AddTaskPage({super.key,this.task,this.isEdit = false});

  @override
  Widget build(BuildContext context,WidgetRef ref) {
    final TextEditingController titleController = useTextEditingController();
    final TextEditingController amountController = useTextEditingController();
    final TextEditingController categoryController = useTextEditingController();

    if (isEdit){
      titleController.text = task!.title;
      amountController.text = task!.amount;
      categoryController.text = task!.category;
    }

    // final selectedDate = useState<DateTime>(DateTime.now());


    final formKey = GlobalKey<FormState>();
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

      body: Column(
        children: [
          SizedBox(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Form(
                key: formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: titleController,
                      decoration: InputDecoration(
                        hintText: 'tittle',
                        labelText: 'title',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        )
                      ),
                      validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'enter the title';
                      }
                      return null;
                    },
                    ),
                    SizedBox(height: 20,),
                    TextFormField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        hintText: 'Amount',
                        labelText: 'amount',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        )
                      ),
                      validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'enter the amount';
                      }
                      return null;
                    },
                    ),
                    SizedBox(height: 20,),
                    TextFormField(
                      controller: categoryController,
                      decoration: InputDecoration(
                        hintText: 'category',
                        labelText: 'category',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        )
                      ),
                      validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'enter the category';
                      }
                      return null;
                    },
                    ),
                            SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: (){
                        if (!formKey.currentState!.validate()) return;

                        if (isEdit) {
                          final updatedTask = ExpenseTasks(
                            title:titleController.text,
                            amount:amountController.text,
                            category:categoryController.text,
                            id: task!.id, createdAt: task!.createdAt
                          );
                          editTask(context: context, task: updatedTask, ref: ref);
                        }else{
                        addTask(
                          ref: ref, 
                          titleController: titleController, 
                          amountController: amountController, 
                          categoryController: categoryController, 
                          context: context, 
                          createdAt: Timestamp.now());
                      }
                      },
                      child: Text('AddExpense'))
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  void addTask({
    required WidgetRef ref,
    required TextEditingController titleController,
    required TextEditingController amountController,
    required TextEditingController categoryController,
    required BuildContext context,
    required Timestamp createdAt, 
  }) {
    ref.read(addExpenseNotifierProvider.notifier).addTask(
      context:context,
      title: titleController.text,
      amount: amountController.text,
      category: categoryController.text,
      createdAt:createdAt

    );
    
  }
}

void editTask({
  required BuildContext context,
  required ExpenseTasks task,
  required WidgetRef ref,
}) {
  print('Title: ${task.title}');
  ref.read(addExpenseNotifierProvider.notifier).editTask(
    context:context,
    task:task,
  );
}