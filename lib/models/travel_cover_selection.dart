class TravelCoverSelection {
  final String coverCode;
  final String coverName;
  final bool isSelected;
  final List<String> selectedMemberIds; // List of member IQAMA numbers or IDs

  TravelCoverSelection({
    required this.coverCode,
    required this.coverName,
    this.isSelected = false,
    List<String>? selectedMemberIds,
  }) : selectedMemberIds = selectedMemberIds ?? [];

  TravelCoverSelection copyWith({
    String? coverCode,
    String? coverName,
    bool? isSelected,
    List<String>? selectedMemberIds,
  }) {
    return TravelCoverSelection(
      coverCode: coverCode ?? this.coverCode,
      coverName: coverName ?? this.coverName,
      isSelected: isSelected ?? this.isSelected,
      selectedMemberIds: selectedMemberIds ?? this.selectedMemberIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'CoverCode': coverCode,
      'CoverName': coverName,
      'IsSelected': isSelected,
      'SelectedMemberIds': selectedMemberIds,
    };
  }
}


