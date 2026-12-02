import 'package:flutter/foundation.dart';

import '../../data/mock_attendance_data.dart';

class LeaveProvider extends ChangeNotifier {
  List<MassLeaveRequest> _leaveRequests = List<MassLeaveRequest>.of(
    MockAttendanceData.leaveRequests,
  );

  List<MassLeaveRequest> get leaveRequests => List.unmodifiable(_leaveRequests);

  int get totalRequests => _leaveRequests.length;

  int get pendingRequests => _countByStatus('Pending');

  int get approvedRequests => _countByStatus('Approved');

  List<MassLeaveRequest> get pendingLeaveRequests {
    return _leaveRequests
        .where((request) => request.status.toLowerCase() == 'pending')
        .toList();
  }

  int _countByStatus(String status) {
    return _leaveRequests
        .where(
          (request) => request.status.toLowerCase() == status.toLowerCase(),
        )
        .length;
  }

  void addLeaveRequest(MassLeaveRequest request) {
    final alreadyExists = _leaveRequests.any(
      (existingRequest) =>
          existingRequest.rollNumber == request.rollNumber &&
          existingRequest.leaveDate.year == request.leaveDate.year &&
          existingRequest.leaveDate.month == request.leaveDate.month &&
          existingRequest.leaveDate.day == request.leaveDate.day,
    );

    if (alreadyExists) return;

    _leaveRequests = [..._leaveRequests, request];
    notifyListeners();
  }

  void updateLeaveStatus({
    required String rollNumber,
    required DateTime leaveDate,
    required String newStatus,
  }) {
    final index = _leaveRequests.indexWhere(
      (request) =>
          request.rollNumber == rollNumber &&
          request.leaveDate.year == leaveDate.year &&
          request.leaveDate.month == leaveDate.month &&
          request.leaveDate.day == leaveDate.day,
    );

    if (index == -1) return;

    final oldRequest = _leaveRequests[index];

    if (oldRequest.status.toLowerCase() != 'pending') return;

    _leaveRequests[index] = MassLeaveRequest(
      studentName: oldRequest.studentName,
      rollNumber: oldRequest.rollNumber,
      className: oldRequest.className,
      leaveDate: oldRequest.leaveDate,
      reason: oldRequest.reason,
      status: newStatus,
    );

    notifyListeners();
  }

  void approveLeave({required String rollNumber, required DateTime leaveDate}) {
    updateLeaveStatus(
      rollNumber: rollNumber,
      leaveDate: leaveDate,
      newStatus: 'Approved',
    );
  }

  void rejectLeave({required String rollNumber, required DateTime leaveDate}) {
    updateLeaveStatus(
      rollNumber: rollNumber,
      leaveDate: leaveDate,
      newStatus: 'Rejected',
    );
  }

  void approveAllPending() {
    var hasChanges = false;

    _leaveRequests = _leaveRequests.map((request) {
      if (request.status.toLowerCase() != 'pending') {
        return request;
      }

      hasChanges = true;

      return MassLeaveRequest(
        studentName: request.studentName,
        rollNumber: request.rollNumber,
        className: request.className,
        leaveDate: request.leaveDate,
        reason: request.reason,
        status: 'Approved',
      );
    }).toList();

    if (hasChanges) {
      notifyListeners();
    }
  }
}
