class PageData {
  final String title;
  final String desc;
  final int pageNumber;

  PageData({required this.title, required this.desc, required this.pageNumber});
  factory PageData.fromMap(Map<String, dynamic> map){
    return PageData(
      title: map['title'],
      desc: map['desc'],
      pageNumber: map['page_number']
    );
  }
}
