import 'exam_result_model.dart';
import 'fee_payment_model.dart';
import 'notice_model.dart';
import 'school_model.dart';
import 'student_model.dart';
import 'teacher_model.dart';

class SampleData {
  static const school = SchoolModel(
    id: 'school-demo',
    name: 'NexaEDU Academy',
    address: 'Kathmandu, Nepal',
    phone: '+977-1-4455667',
    email: 'admin@nexaedu.edu.np',
    academicYear: '2083/84',
    plan: 'Standard',
    principal: 'Anita Shrestha',
  );

  static const students = <StudentModel>[
    StudentModel(
      name: 'Aarav Karki',
      className: 'Class 8',
      section: 'A',
      roll: 7,
      parent: 'Suman Karki',
      phone: '9841000001',
      feeDue: 4200,
      attendanceRate: 0.94,
      grade: 'A',
      status: 'Active',
    ),
    StudentModel(
      name: 'Prakriti Thapa',
      className: 'Class 8',
      section: 'A',
      roll: 12,
      parent: 'Mina Thapa',
      phone: '9841000002',
      feeDue: 0,
      attendanceRate: 0.98,
      grade: 'A+',
      status: 'Active',
    ),
    StudentModel(
      name: 'Bibek Rai',
      className: 'Class 9',
      section: 'B',
      roll: 4,
      parent: 'Kiran Rai',
      phone: '9841000003',
      feeDue: 8900,
      attendanceRate: 0.86,
      grade: 'B+',
      status: 'Active',
    ),
    StudentModel(
      name: 'Nisha Gurung',
      className: 'Class 10',
      section: 'A',
      roll: 18,
      parent: 'Dawa Gurung',
      phone: '9841000004',
      feeDue: 1500,
      attendanceRate: 0.91,
      grade: 'A',
      status: 'Active',
    ),
  ];

  static const teachers = <TeacherModel>[
    TeacherModel(
      name: 'Ramesh Adhikari',
      subjects: ['Mathematics', 'Optional Math'],
      classes: ['Class 8A', 'Class 9B'],
      phone: '9851000001',
      status: 'Active',
    ),
    TeacherModel(
      name: 'Srijana Maharjan',
      subjects: ['Science'],
      classes: ['Class 8A', 'Class 10A'],
      phone: '9851000002',
      status: 'Active',
    ),
    TeacherModel(
      name: 'Manoj Bista',
      subjects: ['English', 'Social Studies'],
      classes: ['Class 9B', 'Class 10A'],
      phone: '9851000003',
      status: 'Active',
    ),
  ];

  static const notices = <NoticeModel>[
    NoticeModel(
      title: 'Terminal exam routine published',
      audience: 'Students, Parents, Teachers',
      date: '2083-03-05',
      description: 'The first terminal examination starts next Sunday.',
    ),
    NoticeModel(
      title: 'Fee clearance reminder',
      audience: 'Parents',
      date: '2083-03-02',
      description: 'Please clear pending monthly dues before report day.',
    ),
    NoticeModel(
      title: 'Teacher training workshop',
      audience: 'Teachers',
      date: '2083-02-29',
      description: 'Digital attendance and marks entry orientation at 10 AM.',
    ),
  ];

  static const payments = <FeePaymentModel>[
    FeePaymentModel(
      student: 'Aarav Karki',
      category: 'Monthly Fee',
      amount: 4200,
      status: 'Partial',
    ),
    FeePaymentModel(
      student: 'Prakriti Thapa',
      category: 'Exam Fee',
      amount: 2500,
      status: 'Paid',
    ),
    FeePaymentModel(
      student: 'Bibek Rai',
      category: 'Monthly Fee',
      amount: 8900,
      status: 'Unpaid',
    ),
    FeePaymentModel(
      student: 'Nisha Gurung',
      category: 'Transport',
      amount: 1500,
      status: 'Partial',
    ),
  ];

  static const results = <ExamResultModel>[
    ExamResultModel(
      student: 'Aarav Karki',
      exam: 'First Terminal',
      gpa: 3.56,
      published: true,
    ),
    ExamResultModel(
      student: 'Prakriti Thapa',
      exam: 'First Terminal',
      gpa: 3.92,
      published: true,
    ),
    ExamResultModel(
      student: 'Bibek Rai',
      exam: 'First Terminal',
      gpa: 3.18,
      published: false,
    ),
    ExamResultModel(
      student: 'Nisha Gurung',
      exam: 'First Terminal',
      gpa: 3.61,
      published: true,
    ),
  ];
}
