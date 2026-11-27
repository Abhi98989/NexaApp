import 'package:material_ui/material_ui.dart';
import '../model/school_image_model.dart';

class ViewImageProvider extends ChangeNotifier {
  // Dummy data
  final List<SchoolImageModel> _images = [
    SchoolImageModel(
      id: 'img1',
      title: 'Annual Sports Day 2024',
      description: 'Students participating in the 100m sprint finals.',
      category: ImageCategory.event,
      imageUrl:
          'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?auto=format&fit=crop&q=80&w=800',
      uploadDate: DateTime.now().subtract(const Duration(days: 2)),
    ),
    SchoolImageModel(
      id: 'img2',
      title: 'Science Fair Winner',
      description: 'First prize awarded to the robotics team.',
      category: ImageCategory.achievement,
      imageUrl:
          'https://images.unsplash.com/photo-1564069114553-7215e1ff1890?auto=format&fit=crop&q=80&w=800',
      uploadDate: DateTime.now().subtract(const Duration(days: 5)),
    ),
    SchoolImageModel(
      id: 'img3',
      title: 'PTA Meeting',
      description: 'Parents and teachers discussing the new curriculum.',
      category: ImageCategory.meeting,
      imageUrl:
          'https://images.unsplash.com/photo-1573164713988-8665fc963095?auto=format&fit=crop&q=80&w=800',
      uploadDate: DateTime.now().subtract(const Duration(days: 10)),
    ),
    SchoolImageModel(
      id: 'img4',
      title: 'Cultural Festival',
      description: 'Traditional dance performance by the seniors.',
      category: ImageCategory.function,
      imageUrl:
          'https://images.unsplash.com/photo-1543857778-c4a1a3e0b2eb?auto=format&fit=crop&q=80&w=800',
      uploadDate: DateTime.now().subtract(const Duration(days: 12)),
    ),
    SchoolImageModel(
      id: 'img5',
      title: 'Inter-School Debate',
      description: 'Our team winning the regional debate championship.',
      category: ImageCategory.achievement,
      imageUrl:
          'https://images.unsplash.com/photo-1551818255-e6e10975bc17?auto=format&fit=crop&q=80&w=800',
      uploadDate: DateTime.now().subtract(const Duration(days: 15)),
    ),
    SchoolImageModel(
      id: 'img6',
      title: 'Staff Meeting',
      description: 'Monthly staff alignment and training session.',
      category: ImageCategory.meeting,
      imageUrl:
          'https://images.unsplash.com/photo-1573164574572-cb89e39749b4?auto=format&fit=crop&q=80&w=800',
      uploadDate: DateTime.now().subtract(const Duration(days: 18)),
    ),
  ];

  List<SchoolImageModel> get images => _images;

  List<SchoolImageModel> getImagesByCategory(ImageCategory? category) {
    if (category == null) return _images;
    return _images.where((img) => img.category == category).toList();
  }
}
