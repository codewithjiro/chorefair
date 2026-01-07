class Validation {
  static bool validateEmail(String email) {
    return email.contains('@') && email.contains('.') && email.length > 5;
  }

  static bool validatePassword(String password) {
    return password.length >= 6;
  }

  static String? validateChoreTitle(String title) {
    if (title.trim().isEmpty) {
      return 'Please enter a chore title';
    }
    if (title.trim().length < 3) {
      return 'Title must be at least 3 characters';
    }
    return null;
  }

  static String? validateDifficultyPoints(int points) {
    if (points < 1 || points > 5) {
      return 'Difficulty must be between 1 and 5';
    }
    return null;
  }

  static String? validateMemberName(String name) {
    if (name.trim().isEmpty) {
      return 'Please enter a name';
    }
    if (name.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  static bool validateDueDate(DateTime? dueDate) {
    if (dueDate == null) return true;
    return dueDate.isAfter(DateTime.now().subtract(const Duration(days: 1)));
  }

  static String? validateAssignedMember(String? memberId, List<String> memberIds) {
    if (memberId == null || memberId.isEmpty) {
      return 'Please select a member';
    }
    if (!memberIds.contains(memberId)) {
      return 'Invalid member selected';
    }
    return null;
  }
}