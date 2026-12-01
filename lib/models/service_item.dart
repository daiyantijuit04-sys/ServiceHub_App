import 'package:flutter/material.dart';

class ServiceIconChoice {
  final String code;
  final String title;
  final IconData iconData;

  const ServiceIconChoice({
    required this.code,
    required this.title,
    required this.iconData,
  });
}

class ServiceItem {
  final String docId;
  final String serviceTitle;
  final String serviceDescription;
  final String iconCode;
  final String userUid;

  const ServiceItem({
    required this.docId,
    required this.serviceTitle,
    required this.serviceDescription,
    required this.iconCode,
    required this.userUid,
  });

  factory ServiceItem.fromMap(String id, Map<String, dynamic> map) {
    return ServiceItem(
      docId: id,
      serviceTitle: (map['title'] as String?) ?? '',
      serviceDescription: (map['description'] as String?) ?? '',
      iconCode: (map['iconKey'] as String?) ?? 'wrench',
      userUid: (map['userId'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': serviceTitle,
      'description': serviceDescription,
      'iconKey': iconCode,
      'userId': userUid,
    };
  }

  static const List<ServiceIconChoice> choices = [
    ServiceIconChoice(code: 'wrench', title: 'Maintenance', iconData: Icons.build_rounded),
    ServiceIconChoice(code: 'spray', title: 'Cleaning', iconData: Icons.cleaning_services_rounded),
    ServiceIconChoice(code: 'bolt', title: 'Electrical', iconData: Icons.bolt_rounded),
    ServiceIconChoice(code: 'plumb', title: 'Plumbing', iconData: Icons.plumbing_rounded),
    ServiceIconChoice(code: 'cargo', title: 'Logistics', iconData: Icons.local_shipping_rounded),
    ServiceIconChoice(code: 'desk', title: 'Support', iconData: Icons.support_agent_rounded),
    ServiceIconChoice(code: 'brush', title: 'Creative', iconData: Icons.brush_rounded),
    ServiceIconChoice(code: 'lock', title: 'Security', iconData: Icons.security_rounded),
  ];

  static IconData iconForCode(String code) {
    for (final choice in choices) {
      if (choice.code == code) return choice.iconData;
    }
    return Icons.miscellaneous_services_rounded;
  }
}