import 'dart:io';

import 'package:auto_cars/core/components/custom_button.dart';
import 'package:auto_cars/core/components/custom_container.dart';
import 'package:auto_cars/core/components/custom_text_field.dart';
import 'package:auto_cars/features/admin/widgets/custom_drop_down.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  TextEditingController model = TextEditingController();
  TextEditingController price = TextEditingController();
  TextEditingController speed = TextEditingController();
  TextEditingController engine = TextEditingController();
  TextEditingController seats = TextEditingController();

  // list of car drop down
  String? carType;

  final List<String> carTypes = ['Sedan', 'SUV', 'Hatchback', 'Coupe', 'Truck'];

  // Picked Image With Image Picker
  File? image;
  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedImage = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedImage != null) {
      setState(() {
        image = File(pickedImage.path);
      });
    }
  }

  // Upload image
  Future<String> uploadImage() async {
    final ref = FirebaseStorage.instance.ref().child(
      'cars/${DateTime.now().millisecondsSinceEpoch}.jpg',
    );

    await ref.putFile(image!);
    return await ref.getDownloadURL();
  }

  Future<void> uploadCar() async {
    if (image == null) return;

    String imageUrl = await uploadImage();

    await FirebaseFirestore.instance.collection('cars').add({
      'model': model.text,
      'price': price.text,
      'speed': speed.text,
      'engine': engine.text,
      'seats': seats.text,
      'image': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Car uploaded successfully')));
  }

  @override
  void dispose() {
    model.dispose();
    price.dispose();
    speed.dispose();
    engine.dispose();
    seats.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        title: Center(child: Text('Admin Page')),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomContainer(
                  width: 45,
                  height: 45,
                  radius: 60,
                  color: Colors.red.shade500,

                  child: image == null
                      ? null
                      : ClipRRect(
                          borderRadius: BorderRadiusGeometry.circular(60),
                          child: Image.file(
                            File(image!.path),
                            width: 45,
                            height: 45,
                            fit: BoxFit.cover,
                          ),
                        ),
                ),
                GestureDetector(
                  onTap: pickImage,
                  child: Icon(CupertinoIcons.share),
                ),
              ],
            ),

            SizedBox(height: 50),

            // Car Details
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: speed,
                    hint: 'Car speed',
                    type: TextInputType.number,
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: CustomTextField(
                    controller: seats,
                    hint: 'Car Seats',
                    type: TextInputType.text,
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: CustomTextField(
                    controller: engine,
                    hint: 'Car Engine',
                    type: TextInputType.number,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            CustomTextField(
              controller: model,
              hint: 'Car model',
              type: TextInputType.text,
            ),


            SizedBox(height: 10),
            CustomTextField(
              controller: price,
              hint: 'Car Price',
              type: TextInputType.text,
            ),

            SizedBox(height: 10),
            CustomDropdown(
              valid: "Please Select one item",
              hint: 'Car Brand',
              value: carType,
              items: carTypes
                  .map(
                    (brand) =>
                        DropdownMenuItem(value: brand, child: Text(brand)),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  carType = value as String;
                });
              },
            ),



            SizedBox(height: 30),
            CustomButton(
              onTap: uploadCar,
              width: double.infinity,
              height: 45,
              radius: 15,
              color: Colors.red,
              child: Center(
                child: Text(
                  'Add Car',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
