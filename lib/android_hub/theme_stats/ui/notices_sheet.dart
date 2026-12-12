import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_theme.dart';
import '../state/providers.dart';

class NoticesSheet extends ConsumerWidget {
  const NoticesSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const NoticesSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticesProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: AppColors.cardOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.lineOf(context),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Text(
                  'Notifications & Alerts',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textOf(context),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.close_rounded, size: 20, color: AppColors.textOf(context)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.lineOf(context)),
          Expanded(
            child: noticesAsync.when(
              loading: () => Center(
                child: CircularProgressIndicator(color: AppColors.accentOf(context)),
              ),
              error: (e, _) => Center(
                child: Text('$e', style: TextStyle(color: AppColors.mutedOf(context))),
              ),
              data: (notices) {
                if (notices.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_off_outlined, size: 40, color: AppColors.mutedOf(context)),
                        const SizedBox(height: 10),
                        Text(
                          'No system notices',
                          style: TextStyle(color: AppColors.mutedOf(context), fontSize: 14),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  itemCount: notices.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final n = notices[i];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: n.read
                            ? AppColors.cardOf(context)
                            : AppColors.cardHiOf(context),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: n.read
                              ? AppColors.lineOf(context)
                              : AppColors.accentOf(context).withValues(alpha: .35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: n.read
                                      ? Colors.transparent
                                      : AppColors.accentOf(context),
                                ),
                              ),
                              if (!n.read) const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  n.title,
                                  style: TextStyle(
                                    fontWeight: n.read ? FontWeight.w600 : FontWeight.w800,
                                    fontSize: 14,
                                    color: AppColors.textOf(context),
                                  ),
                                ),
                              ),
                              if (n.createTime > 0)
                                Text(
                                  Fmt.ago(n.createTime > 1e11 ? n.createTime : n.createTime * 1000),
                                  style: TextStyle(color: AppColors.mutedOf(context), fontSize: 11),
                                ),
                            ],
                          ),
                          if (n.content.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              n.content,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textOf(context),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
