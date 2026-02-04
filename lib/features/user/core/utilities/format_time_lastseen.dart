class FormatTimeLastSeen{
  String formatLastSeen(String? isoString) {
    if (isoString == null || isoString.isEmpty) return '';
    try {
      final dateTime = DateTime.tryParse(isoString);
      if (dateTime == null) return isoString;

      return "${dateTime.year}-${_twoDigits(dateTime.month)}-${_twoDigits(dateTime.day)} "
          "${_twoDigits(dateTime.hour)}:${_twoDigits(dateTime.minute)}:${_twoDigits(dateTime.second)}";
    } catch (e) {
      return isoString;
    }
  }
  String _twoDigits(int n) => n.toString().padLeft(2, '0');

}