import 'package:attendance/AttendanceCard.dart';
import 'package:attendance/AttendanceHelper.dart';
import 'package:attendance/AttendanceModel.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  _AttendanceScreenState createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();
  List<Attendance> _attendanceList = [];

  @override
  void initState() {
    super.initState();
    _fetchAttendance();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _fetchAttendance() async {
    final attendance = await DatabaseHelper.instance.getAllAttendance();
    setState(() {
      _attendanceList = attendance;
    });
  }

  Future<void> _addAttendance() async {
    final name = _nameController.text.trim();
    final date = _dateController.text.trim();
    final remark = _remarkController.text.trim();

    if (name.isEmpty || date.isEmpty) {
      _showSnackBar('Please enter both name and date!', Colors.red);
      return;
    }

    final newAttendance = Attendance(
      name: name,
      date: date,
      remark: remark,
    );
    await DatabaseHelper.instance.addAttendance(newAttendance);
    _fetchAttendance();
    _nameController.clear();
    _dateController.clear();
    _remarkController.clear();
    _showSnackBar('Attendance added successfully!', Colors.green);
  }

  Future<void> _editAttendance(
      int id, String newName, String newDate, String newRemark) async {
    if (newName.isEmpty || newDate.isEmpty) {
      _showSnackBar('Please enter both name and date!', Colors.red);
      return;
    }

    final updatedAttendance = Attendance(
      id: id,
      name: newName,
      date: newDate,
      remark: newRemark,
    );
    await DatabaseHelper.instance.updateAttendance(updatedAttendance);
    _fetchAttendance();
    _showSnackBar('Attendance updated successfully!', Colors.green);
  }

  Future<void> _deleteAttendance(int id) async {
    await DatabaseHelper.instance.deleteAttendance(id);
    _fetchAttendance();
    _showSnackBar('Attendance deleted successfully!', Colors.orange);
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(0xFF3E595F),
              onSurface: Color(0xFF3E595F),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Color(0xFF3E595F),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  void _showAddEditDialog({Attendance? attendance}) {
    final bool isEditing = attendance != null;
    final TextEditingController nameCtrl =
        TextEditingController(text: isEditing ? attendance.name : '');
    final TextEditingController dateCtrl =
        TextEditingController(text: isEditing ? attendance.date : '');
    final TextEditingController remarkCtrl =
        TextEditingController(text: isEditing ? attendance.remark : '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            isEditing ? 'Edit Attendance' : 'Add Attendance',
            style: TextStyle(
                color: Color(0xFF3E595F), fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Enter Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: dateCtrl,
                  decoration: InputDecoration(
                    labelText: 'Select Date',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  readOnly: true,
                  onTap: () => _selectDate(context, dateCtrl),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: remarkCtrl,
                  decoration: InputDecoration(
                    labelText: 'Enter Code',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.code),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Color(0xFF3E595F),
                textStyle: TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF3E595F),
                foregroundColor: Colors.white,
                textStyle: TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                if (isEditing) {
                  _editAttendance(
                    attendance.id!,
                    nameCtrl.text.trim(),
                    dateCtrl.text.trim(),
                    remarkCtrl.text.trim(),
                  );
                } else {
                  _nameController.text = nameCtrl.text;
                  _dateController.text = dateCtrl.text;
                  _remarkController.text = remarkCtrl.text;
                  _addAttendance();
                }
                Navigator.pop(context);
              },
              child: Text(isEditing ? 'Save' : 'Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Attendance App',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        backgroundColor: Color(0xFF3E595F),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: () => _showAddEditDialog(),
              icon: Icon(Icons.add, color: Colors.white),
              label: Text(
                'Add New Attendance',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF3E595F),
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                minimumSize: Size(double.infinity, 50),
              ),
            ),
          ),
          Expanded(
            child: _attendanceList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.info_outline,
                            size: 60, color: Colors.grey[400]),
                        SizedBox(height: 10),
                        Text(
                          'No attendance records yet. Add one!',
                          style:
                              TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _attendanceList.length,
                    itemBuilder: (context, index) {
                      final attendance = _attendanceList[index];
                      return AttendanceCard(
                        attendance: attendance,
                        onEdit: () =>
                            _showAddEditDialog(attendance: attendance),
                        onDelete: () => _deleteAttendance(attendance.id!),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
