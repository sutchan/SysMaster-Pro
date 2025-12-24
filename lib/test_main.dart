import 'package:flutter/material.dart';



void main() {

  runApp(const MyApp());

}



class MyApp extends StatelessWidget {

  const MyApp({Key? key}) : super(key: key);



  @override

  Widget build(BuildContext context) {

    return MaterialApp(

      title: 'SysMaster-Pro Test',

      debugShowCheckedModeBanner: false,

      theme: ThemeData(primarySwatch: Colors.blue),

      home: const TestHomePage(),

    );

  }

}



class TestHomePage extends StatelessWidget {

  const TestHomePage({Key? key}) : super(key: key);



  @override

  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text('SysMaster-Pro Test'),

      ),

      body: const Center(

        child: Text('Hello, SysMaster-Pro!'),

      ),

    );

  }

}

