import 'firebase_options.dart'; // <- must match your file name exactly
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Feedback App',
      theme: ThemeData(primarySwatch: Colors.green),
      home: FeedbackPage(),
    );
  }
}

class FeedbackPage extends StatefulWidget {
  @override
  _FeedbackPageState createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _feedbackController = TextEditingController();
  double _rating = 3;

  final CollectionReference feedbacks = FirebaseFirestore.instance.collection(
    'feedbacks',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Smart Feedback App')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(labelText: 'Name'),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Enter name' : null,
                  ),
                  SizedBox(height: 10),
                  TextFormField(
                    controller: _feedbackController,
                    decoration: InputDecoration(labelText: 'Feedback'),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Enter feedback'
                        : null,
                  ),
                  SizedBox(height: 10),
                  Text('Rating:'),
                  RatingBar.builder(
                    initialRating: _rating,
                    minRating: 1,
                    maxRating: 5,
                    itemBuilder: (context, _) =>
                        Icon(Icons.star, color: Colors.amber),
                    onRatingUpdate: (rating) {
                      _rating = rating;
                    },
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    child: Text('Submit Feedback'),
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        await feedbacks.add({
                          'name': _nameController.text,
                          'feedback': _feedbackController.text,
                          'rating': _rating,
                          'timestamp': FieldValue.serverTimestamp(),
                        });
                        _nameController.clear();
                        _feedbackController.clear();
                        setState(() {
                          _rating = 3;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Feedback submitted!')),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: feedbacks
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return Text('Loading...');
                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      return ListTile(
                        title: Text(data['name'] ?? ''),
                        subtitle: Text(data['feedback'] ?? ''),
                        trailing: Text('${data['rating'] ?? 0} ⭐'),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
