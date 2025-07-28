import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expensemanagerapp/expense_tasks.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'add_expense_notifier.g.dart';

@riverpod
class AddExpenseNotifier extends _$AddExpenseNotifier {
  @override
  Future<List<ExpenseTasks>> build() async {
    return await fetchTask();
  }

 Future<void> addTask({
  required String title,
  required String amount,
  required String category,
  required BuildContext context, required createdAt,
 })async{
  final value = state.value!;
  final data = {'title': title, 'amount': amount, 'category': category, 'created_at': Timestamp.now()};

  final db = FirebaseFirestore.instance;

  String docId = '';
  await db.collection('tasks').add(data).then((value){
    docId = value.id;
  });

  final newTask = ExpenseTasks(id: docId, title: title, amount:amount, category: category, createdAt: createdAt, );

  state = AsyncValue.data([...value, newTask]);
  Navigator.of(context).pop();
 }

 //edittask
 void editTask({required BuildContext context, required ExpenseTasks task}) async {

  final value = <String, String>{
    "title":task.title,
    "amount":task.amount,
    "category":task.category,
    
  };
  print('task id: ${task.id}');
  await FirebaseFirestore.instance
        .collection("tasks") 
        .doc(task.id)
        .set(value)
        .onError((e, _) => print('Error updating document: $e'));

        final index = state.value!.indexWhere((element) => element.id == task.id);

        state.value![index] = task;
        state = AsyncValue.data([...state.value!]);
        Navigator.of(context).pop();
 }
 Future<void> deleteTask({
  required BuildContext context,
  required ExpenseTasks task
}) async {
  final db = FirebaseFirestore.instance;

  await db.collection('tasks').doc(task.id).delete().then(
    (doc) => print("Document deleted"),
    onError: (e) => print("Error updating document $e"),
  );

  final current = state.value!;
  current.removeWhere((t) =>  t.id == task.id);
  state = AsyncValue.data([...current]);
}
}


Future<List<ExpenseTasks>> fetchTask() async {
  final db = FirebaseFirestore.instance;
  final List<ExpenseTasks> tasks = [];
  Map data;

  final querySnapshot = await db.collection('tasks').get();
  final docs = querySnapshot.docs;

  for (int i=0; i<docs.length; i++){
    data =docs[i].data();
    print(data);
    tasks.add(
      ExpenseTasks(
        title: data['title'], 
        amount: data['amount'], 
        category: data['category'], 
        id: docs[i].id, createdAt: data['created_at'] ?? Timestamp.now(), 

      ),
    );
  }
  return tasks;
}

