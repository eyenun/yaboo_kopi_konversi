import 'package:flutter/material.dart';

const Color primaryColor = Color(0xFFF26A21);
const Color backgroundColor = Color(0xFFFAF8F5);
const Color textColor = Color(0xFF292521);
const Color mutedColor = Color(0xFF77716B);
const Color borderColor = Color(0xFFE5DED6);
const Color successColor = Color(0xFF27845A);
const Color dangerColor = Color(0xFFD94B45);
const Color warningColor = Color(0xFFE5A23B);

String formatRupiah(num? value) {
  if (value == null) return 'Tidak tersedia';

  final rounded = value.round();
  final negative = rounded < 0;
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();

  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }

  return '${negative ? '-' : ''}Rp ${buffer.toString()}';
}

String formatNumber(num value) {
  final digits = value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
  final parts = digits.split('.');
  final integer = parts.first;
  final buffer = StringBuffer();

  for (int i = 0; i < integer.length; i++) {
    if (i > 0 && (integer.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(integer[i]);
  }

  if (parts.length > 1) {
    return '${buffer.toString()},${parts[1]}';
  }

  return buffer.toString();
}

Widget emptyData({
  required String title,
  required String description,
  IconData icon = Icons.insert_chart_outlined,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: borderColor),
    ),
    child: Column(
      children: [
        Icon(icon, size: 34, color: mutedColor),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: textColor,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          description,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, height: 1.5, color: mutedColor),
        ),
      ],
    ),
  );
}

Widget sectionTitle(String title, String subtitle) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(fontSize: 12, color: mutedColor)),
    ],
  );
}

Widget sourceLabel(String text) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFFCEFE5),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.bold,
        color: primaryColor,
      ),
    ),
  );
}

Color priorityColor(String status) {
  switch (status.toLowerCase()) {
    case 'tinggi':
    case 'kritis':
      return dangerColor;
    case 'sedang':
      return warningColor;
    case 'aman':
      return successColor;
    default:
      return mutedColor;
  }
}

class SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;

  const SummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    this.iconColor = primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: mutedColor),
                ),
              ),
              Icon(icon, color: iconColor, size: 20),
            ],
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: mutedColor),
          ),
        ],
      ),
    );
  }
}
