 class ExtractFirestUrl{
   String? extractFirstUrl(String input) {
     final regex = RegExp(
       r'((https?:\/\/)?([a-zA-Z0-9-]+\.)+[a-zA-Z]{2,}(\/\S*)?)',
       caseSensitive: false,
     );
     final match = regex.firstMatch(input);
     if (match == null) return null;
     var url = match.group(0)!;
     if (!url.startsWith('http://') && !url.startsWith('https://')) {
       url = 'https://$url';
     }
     return url;
   }
 }