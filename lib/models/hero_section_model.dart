import 'package:cloud_firestore/cloud_firestore.dart';
import 'hero_slide_model.dart';

class HeroSectionModel {
  final List<HeroSlideModel> slides;
  final bool autoPlay;
  final int autoPlayInterval; // Default interval in seconds
  final bool showIndicators;
  final int transitionDuration; // Animation duration in milliseconds
  final DateTime lastUpdated;
  final String updatedBy;

  HeroSectionModel({
    required this.slides,
    this.autoPlay = true,
    this.autoPlayInterval = 5,
    this.showIndicators = true,
    this.transitionDuration = 300,
    required this.lastUpdated,
    required this.updatedBy,
  });

  // Default hero section
  factory HeroSectionModel.defaultHeroSection() {
    return HeroSectionModel(
      slides: [HeroSlideModel.defaultSlide()],
      autoPlay: true,
      autoPlayInterval: 5,
      showIndicators: true,
      transitionDuration: 300,
      lastUpdated: DateTime.now(),
      updatedBy: 'system',
    );
  }

  // Create from Firestore map
  factory HeroSectionModel.fromMap(Map<String, dynamic> map) {
    List<HeroSlideModel> slides = [];
    if (map['slides'] != null) {
      slides = (map['slides'] as List)
          .map((slide) => HeroSlideModel.fromMap(slide as Map<String, dynamic>))
          .toList();
    }
    
    return HeroSectionModel(
      slides: slides,
      autoPlay: map['autoPlay'] ?? true,
      autoPlayInterval: map['autoPlayInterval'] ?? 5,
      showIndicators: map['showIndicators'] ?? true,
      transitionDuration: map['transitionDuration'] ?? 300,
      lastUpdated: map['lastUpdated'] != null
          ? (map['lastUpdated'] as Timestamp).toDate()
          : DateTime.now(),
      updatedBy: map['updatedBy'] ?? 'system',
    );
  }

  // Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'slides': slides.map((slide) => slide.toMap()).toList(),
      'autoPlay': autoPlay,
      'autoPlayInterval': autoPlayInterval,
      'showIndicators': showIndicators,
      'transitionDuration': transitionDuration,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'updatedBy': updatedBy,
    };
  }

  // Copy with method for updates
  HeroSectionModel copyWith({
    List<HeroSlideModel>? slides,
    bool? autoPlay,
    int? autoPlayInterval,
    bool? showIndicators,
    int? transitionDuration,
    DateTime? lastUpdated,
    String? updatedBy,
  }) {
    return HeroSectionModel(
      slides: slides ?? this.slides,
      autoPlay: autoPlay ?? this.autoPlay,
      autoPlayInterval: autoPlayInterval ?? this.autoPlayInterval,
      showIndicators: showIndicators ?? this.showIndicators,
      transitionDuration: transitionDuration ?? this.transitionDuration,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  @override
  String toString() {
    return 'HeroSectionModel(slides: ${slides.length}, autoPlay: $autoPlay, lastUpdated: $lastUpdated, updatedBy: $updatedBy)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HeroSectionModel &&
        other.slides == slides &&
        other.autoPlay == autoPlay &&
        other.autoPlayInterval == autoPlayInterval &&
        other.showIndicators == showIndicators &&
        other.transitionDuration == transitionDuration &&
        other.lastUpdated == lastUpdated &&
        other.updatedBy == updatedBy;
  }

  @override
  int get hashCode {
    return slides.hashCode ^
        autoPlay.hashCode ^
        autoPlayInterval.hashCode ^
        showIndicators.hashCode ^
        transitionDuration.hashCode ^
        lastUpdated.hashCode ^
        updatedBy.hashCode;
  }
}
