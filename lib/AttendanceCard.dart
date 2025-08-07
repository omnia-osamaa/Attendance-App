import 'package:attendance/AttendanceModel.dart';
import 'package:flutter/material.dart';

class AttendanceCard extends StatelessWidget {
  final Attendance attendance;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AttendanceCard({
    Key? key,
    required this.attendance,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        title: Text(
          attendance.name,
          style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF3E595F),
              fontSize: 20),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              'Code: ${attendance.remark}',
              style: TextStyle(color: Colors.grey[700]),
            ),
            SizedBox(height: 4),
            Text(
              'Date: ${attendance.date}',
              style: TextStyle(color: Colors.grey[700]),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                Icons.edit,
                color: Color(0xFF3E595F),
              ),
              onPressed: onEdit,
              tooltip: 'Edit Attendance',
            ),
            IconButton(
              icon: Icon(
                Icons.delete,
                color: Color(0xFFD32F2F),
              ),
              onPressed: onDelete,
              tooltip: 'Delete Attendance',
            ),
          ],
        ),
      ),
    );
  }
}
