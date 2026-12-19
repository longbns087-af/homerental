import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/property.dart';
import '../services/directions_service.dart';
import '../state/tenant_app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/property_image.dart';

class OwnerContactScreen extends StatefulWidget {
  const OwnerContactScreen({
    super.key,
    required this.property,
    required this.appState,
  });

  final Property property;
  final TenantAppState appState;

  @override
  State<OwnerContactScreen> createState() => _OwnerContactScreenState();
}

class _OwnerContactScreenState extends State<OwnerContactScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _messageController;

  String _tourMode = 'In-Person Tour';
  int _selectedDateIndex = 0;
  int _selectedTimeIndex = 1;

  static const List<String> _dateOptions = [
    'Tomorrow',
    'Thu, Dec 11',
    'Fri, Dec 12',
    'Sat, Dec 13',
    'Sun, Dec 14',
  ];

  static const List<String> _timeSlots = [
    '10:00 AM',
    '12:30 PM',
    '3:00 PM',
    '5:30 PM',
  ];

  static const List<String> _quickPrompts = [
    'Is this property still available?',
    'Are pets allowed?',
    'What utilities are included?',
    'Can I request a flexible lease term?',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _messageController = TextEditingController(
      text:
          'Hi ${widget.property.owner.name.split(' ').first}, I am interested in renting "${widget.property.title}" and would love to schedule a tour.',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _handleCall() async {
    final launched =
        await DirectionsService.launchPhoneCall(widget.property.owner.phone);
    if (!launched && mounted) {
      _copyPhone(
        message:
            'Dialer unavailable here. Copied ${widget.property.owner.phone}.',
      );
    }
  }

  Future<void> _handleSms() async {
    final launched = await DirectionsService.launchSms(
      widget.property.owner.phone,
      body:
          'Hi ${widget.property.owner.name}, I am inquiring about ${widget.property.title}.',
    );
    if (!launched && mounted) {
      _copyPhone(
        message:
            'SMS app unavailable. Copied ${widget.property.owner.phone}.',
      );
    }
  }

  Future<void> _handleEmail() async {
    final launched = await DirectionsService.launchEmail(
      email: widget.property.owner.email,
      subject: 'Rental Inquiry: ${widget.property.title}',
      body: _messageController.text.trim(),
    );
    if (!launched && mounted) {
      await Clipboard.setData(
        ClipboardData(text: widget.property.owner.email),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Email app unavailable. Copied ${widget.property.owner.email}.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _copyPhone({String? message}) async {
    await Clipboard.setData(
      ClipboardData(text: widget.property.owner.phone),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message ?? 'Copied phone number: ${widget.property.owner.phone}',
          ),
        ),
      );
    }
  }

  void _submitInquiry() {
    if (!_formKey.currentState!.validate()) return;

    final inquiry = TenantInquiry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      propertyId: widget.property.id,
      propertyTitle: widget.property.title,
      ownerName: widget.property.owner.name,
      tenantName: _nameController.text.trim(),
      tenantPhone: _phoneController.text.trim(),
      tenantEmail: _emailController.text.trim(),
      message: _messageController.text.trim(),
      tourDateLabel: _dateOptions[_selectedDateIndex],
      tourTimeSlot: _timeSlots[_selectedTimeIndex],
      tourMode: _tourMode,
      createdAt: DateTime.now(),
    );

    widget.appState.submitInquiry(inquiry);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.success,
          size: 48,
        ),
        title: const Text(
          'Inquiry Sent!',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Your $_tourMode request for ${inquiry.tourDateLabel} at ${inquiry.tourTimeSlot} has been sent to ${widget.property.owner.name}.',
          textAlign: TextAlign.center,
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final owner = widget.property.owner;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Owner'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: AppColors.accentLight,
                          backgroundImage: NetworkImage(owner.avatarUrl),
                          onBackgroundImageError: (_, __) {},
                          child: Text(
                            owner.initials,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      owner.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (owner.isVerified) ...[
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.verified_rounded,
                                      size: 18,
                                      color: AppColors.accent,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                owner.role,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                owner.responseTime,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      owner.bio,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _OwnerStat(
                            value: '${owner.rating}',
                            label: '${owner.reviewCount} reviews',
                          ),
                          _OwnerStat(
                            value: '${owner.responseRatePercent}%',
                            label: 'Response rate',
                          ),
                          _OwnerStat(
                            value: owner.languages.join(', '),
                            label: 'Languages',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickContactButton(
                            icon: Icons.call_rounded,
                            label: 'Call',
                            onTap: _handleCall,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _QuickContactButton(
                            icon: Icons.sms_outlined,
                            label: 'SMS',
                            onTap: _handleSms,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _QuickContactButton(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            onTap: _handleEmail,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _QuickContactButton(
                            icon: Icons.copy_rounded,
                            label: 'Copy #',
                            onTap: _copyPhone,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 68,
                      height: 60,
                      child: PropertyImage(
                        imageUrl: widget.property.imageUrls.first,
                        title: widget.property.title,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.property.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.property.fullAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '\$${widget.property.monthlyRent}/mo · ${widget.property.availableFrom}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Schedule a Viewing',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'In-Person Tour',
                  icon: Icon(Icons.home_outlined, size: 17),
                  label: Text('In-Person Tour'),
                ),
                ButtonSegment(
                  value: 'Video Tour',
                  icon: Icon(Icons.videocam_outlined, size: 17),
                  label: Text('Video Tour'),
                ),
              ],
              selected: {_tourMode},
              onSelectionChanged: (selection) {
                setState(() => _tourMode = selection.first);
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _dateOptions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final selected = index == _selectedDateIndex;
                  return ChoiceChip(
                    label: Text(_dateOptions[index]),
                    selected: selected,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) =>
                        setState(() => _selectedDateIndex = index),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_timeSlots.length, (index) {
                final selected = index == _selectedTimeIndex;
                return ChoiceChip(
                  label: Text(_timeSlots[index]),
                  selected: selected,
                  showCheckmark: false,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  onSelected: (_) =>
                      setState(() => _selectedTimeIndex = index),
                );
              }),
            ),
            const SizedBox(height: 22),
            const Text(
              'Send Message to Owner',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Your Full Name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 7) {
                        return 'Please enter a valid phone number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      if (value == null || !value.contains('@')) {
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Quick Questions',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _quickPrompts.map((prompt) {
                      return ActionChip(
                        label: Text(
                          prompt,
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: AppColors.surfaceMuted,
                        onPressed: () {
                          final current = _messageController.text.trim();
                          _messageController.text = current.isEmpty
                              ? prompt
                              : '$current\n$prompt';
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _messageController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Message',
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 10) {
                        return 'Please write a short message for the owner';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _submitInquiry,
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text('Send Inquiry & Request Tour'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OwnerStat extends StatelessWidget {
  const _OwnerStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _QuickContactButton extends StatelessWidget {
  const _QuickContactButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
