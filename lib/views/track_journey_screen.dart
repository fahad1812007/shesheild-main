import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';


class TrackJourneyScreen extends StatefulWidget {
  const TrackJourneyScreen({super.key});

  @override
  State<TrackJourneyScreen> createState() =>
      _TrackJourneyScreenState();
}


class _TrackJourneyScreenState extends State<TrackJourneyScreen> {

  final TextEditingController otpController =
      TextEditingController();


  bool verified = false;

  LatLng? userLocation;


  Future<void> verifyOTP() async {

    String otp = otpController.text.trim();


    if(otp.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Enter OTP")
        )
      );
      return;
    }


    var result = await FirebaseFirestore.instance
        .collection("journeys")
        .where("otp", isEqualTo: otp)
        .get();



    if(result.docs.isNotEmpty){

      setState(() {
        verified = true;
      });


      listenLocation(
        result.docs.first.id
      );


    }else{

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invalid OTP")
        )
      );

    }

  }



  void listenLocation(String journeyId){


    FirebaseFirestore.instance
        .collection("journeys")
        .doc(journeyId)
        .snapshots()
        .listen((snapshot){


          if(snapshot.exists){

            var data = snapshot.data();


            setState(() {

              userLocation = LatLng(
                data!['latitude'],
                data['longitude']
              );

            });


          }


        });

  }



  @override
  Widget build(BuildContext context) {


    return Scaffold(

      appBar: AppBar(
        title: const Text(
          "Track Journey"
        ),
      ),


      body: Column(

        children: [


          if(!verified)

          Padding(
            padding: const EdgeInsets.all(20),

            child: Column(

              children: [


                TextField(

                  controller: otpController,

                  keyboardType:
                  TextInputType.number,

                  decoration:
                  const InputDecoration(

                    labelText:
                    "Enter Journey OTP",

                    border:
                    OutlineInputBorder(),

                  ),

                ),


                const SizedBox(height:20),


                ElevatedButton(

                  onPressed: verifyOTP,

                  child:
                  const Text(
                    "Start Tracking"
                  ),

                )


              ],

            ),

          ),



          if(verified)


          Expanded(

            child:

            userLocation == null

            ?

            const Center(
              child:
              CircularProgressIndicator()
            )


            :

            GoogleMap(

              initialCameraPosition:

              CameraPosition(

                target:
                userLocation!,

                zoom:16,

              ),


              markers: {

                Marker(

                  markerId:
                  const MarkerId(
                    "user"
                  ),

                  position:
                  userLocation!,

                )

              },


            ),


          )


        ],

      ),

    );

  }

}