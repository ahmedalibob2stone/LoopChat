import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';


class BuildTimesTampAndSeen extends StatelessWidget {
  final String date;

  final bool isSeen;

  final bool isLocalBlocked;
  final bool isTempMessage;


  const BuildTimesTampAndSeen({
    Key? key,
    required this.date,
    required this.isSeen,
    required this.isLocalBlocked ,
    required  this.isTempMessage,

  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 4,
      right: 5,
      child: Row(
        children: [
          Text(
            date,
            style: const TextStyle(fontSize: 10, color: Colors.white60),
          ),
          const SizedBox(width: 2),
          Icon(
            isLocalBlocked
                ? Icons.error
                : (isTempMessage
                ? Icons.access_time
                : (isSeen ? Icons.done_all : Icons.done)),
            size: 15,
            color: isLocalBlocked
                ? Colors.red
                : (isTempMessage
                ? Colors.grey
                : (isSeen ? Colors.blue : Colors.white60)),
          ),
        ],
      ),
    );
  }
}