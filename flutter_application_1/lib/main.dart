import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      home: const HomePage(),
    );
  }
}

// MODEL
class Task {
  String title;
  String description;
  String category;
  String priority;
  DateTime deadline;
  double progress;
  bool isCompleted;

  Task({
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.deadline,
    this.progress = 0.0,
    this.isCompleted = false,
  });
}

// HOME
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Task> tasks = [];
  String selectedCategory = "All";

  // FILTER
  List<Task> get filteredTasks {
    if (selectedCategory == "All") return tasks;
    return tasks
        .where((task) => task.category == selectedCategory)
        .toList();
  }

  // ADD
  void addTask() async {
    TextEditingController title = TextEditingController();
    TextEditingController desc = TextEditingController();

    String category = "Kuliah";
    String priority = "Medium";
    DateTime deadline = DateTime.now();

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setModal) {
          return AlertDialog(
            title: const Text("Tambah Target"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(controller: title, decoration: const InputDecoration(labelText: "Judul")),
                  TextField(controller: desc, decoration: const InputDecoration(labelText: "Deskripsi")),

                  const SizedBox(height: 10),

                  DropdownButton<String>(
                    value: category,
                    items: ["Kuliah", "Pribadi", "Project"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => setModal(() => category = val!),
                  ),

                  DropdownButton<String>(
                    value: priority,
                    items: ["Low", "Medium", "High"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => setModal(() => priority = val!),
                  ),

                  TextButton(
                    onPressed: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: deadline,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setModal(() => deadline = picked);
                      }
                    },
                    child: Text("Pilih Deadline: ${deadline.toLocal().toString().split(' ')[0]}"),
                  )
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
              ElevatedButton(
                onPressed: () {
                  if (title.text.isNotEmpty) {
                    setState(() {
                      tasks.add(Task(
                        title: title.text,
                        description: desc.text,
                        category: category,
                        priority: priority,
                        deadline: deadline,
                      ));
                    });
                  }
                  Navigator.pop(context);
                },
                child: const Text("Tambah"),
              ),
            ],
          );
        },
      ),
    );
  }

  // EDIT
  void editTask(int index) async {
    Task task = tasks[index];

    TextEditingController title = TextEditingController(text: task.title);
    TextEditingController desc = TextEditingController(text: task.description);

    String category = task.category;
    String priority = task.priority;
    DateTime deadline = task.deadline;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setModal) {
          return AlertDialog(
            title: const Text("Edit Target"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(controller: title),
                  TextField(controller: desc),

                  DropdownButton<String>(
                    value: category,
                    items: ["Kuliah", "Pribadi", "Project"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => setModal(() => category = val!),
                  ),

                  DropdownButton<String>(
                    value: priority,
                    items: ["Low", "Medium", "High"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => setModal(() => priority = val!),
                  ),

                  TextButton(
                    onPressed: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: deadline,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setModal(() => deadline = picked);
                      }
                    },
                    child: Text("Deadline: ${deadline.toLocal().toString().split(' ')[0]}"),
                  )
                ],
              ),
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    task.title = title.text;
                    task.description = desc.text;
                    task.category = category;
                    task.priority = priority;
                    task.deadline = deadline;
                  });
                  Navigator.pop(context);
                },
                child: const Text("Simpan"),
              )
            ],
          );
        },
      ),
    );
  }

  // PROGRESS
  void updateProgress(int index, double val) {
    setState(() {
      tasks[index].progress =
          (tasks[index].progress + val).clamp(0.0, 1.0);

      if (tasks[index].progress == 1.0 && !tasks[index].isCompleted) {
        tasks[index].isCompleted = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${tasks[index].title} selesai!")),
        );
      }
    });
  }

  // DELETE
  void deleteTask(int index) {
    setState(() => tasks.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Progress Tracker"),
        backgroundColor: const Color(0xFFD9D9D9),
        foregroundColor: Colors.black,
      ),

      body: Column(
        children: [
          // FILTER BUTTON
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ["All", "Kuliah", "Pribadi", "Project"]
                .map((cat) => ElevatedButton(
                      onPressed: () {
                        setState(() => selectedCategory = cat);
                      },
                      child: Text(cat),
                    ))
                .toList(),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: filteredTasks.length,
              itemBuilder: (context, index) {
                final task = filteredTasks[index];

                return GestureDetector(
                  onTap: () => editTask(tasks.indexOf(task)),
                  child: Container(
                    margin: const EdgeInsets.all(10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(task.description),
                        Text("Kategori: ${task.category}"),
                        Text("Prioritas: ${task.priority}"),
                        Text("Deadline: ${task.deadline.toString().split(' ')[0]}"),

                        const SizedBox(height: 10),

                        
                        CircularPercentIndicator(
                          radius: 50, // API 1
                          lineWidth: 8, // API 2
                          percent: task.progress, // API 3
                          animation: true, // API 4
                          animationDuration: 800, // API 5
                          circularStrokeCap: CircularStrokeCap.round, // API 6
                          backgroundColor: Colors.grey.shade300, // API 7
                          progressColor: Colors.grey.shade700, // API 8
                          center: Text("${(task.progress * 100).toInt()}%"), // API 9
                        ),

                        const SizedBox(height: 10),

                        LinearPercentIndicator(
                          percent: task.progress, // API 10
                          lineHeight: 8, // API 11
                          animation: true, // API 12
                          barRadius: const Radius.circular(10), // API 13
                          backgroundColor: Colors.grey.shade300, // API 14
                          progressColor: Colors.grey.shade700, // API 15
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton(
                                onPressed: () => updateProgress(tasks.indexOf(task), -0.1),
                                child: const Text("-")),
                            ElevatedButton(
                                onPressed: () => updateProgress(tasks.indexOf(task), 0.1),
                                child: const Text("+")),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteTask(tasks.indexOf(task)),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: addTask,
        child: const Icon(Icons.add),
      ),
    );
  }
}
