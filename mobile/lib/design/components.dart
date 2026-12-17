import 'package:flutter/material.dart';

import '../core/money.dart';
import '../domain/models.dart';
import '../app/l10n.dart';
import '../design/icons.dart';
import '../design/tokens.dart';

class MoneyText extends StatelessWidget {
  const MoneyText({
    super.key,
    required this.paise,
    this.style,
    this.hidden = false,
    this.prefix = '',
    this.semanticPrefix = '',
  });

  final int paise;
  final TextStyle? style;
  final bool hidden;
  final String prefix;
  final String semanticPrefix;

  @override
  Widget build(BuildContext context) {
    final formatted = hidden ? '₹••••' : '$prefix${formatPaiseInr(paise)}';
    final semLabel = hidden
        ? 'Amount hidden'
        : '$semanticPrefix${formatPaiseInr(paise)}';
    return Semantics(
      label: semLabel,
      child: Text(
        formatted,
        style: (style ?? HisabiType.rowAmount).copyWith(
          fontFeatures: HisabiType.tabular,
        ),
      ),
    );
  }
}

class SyncIndicator extends StatelessWidget {
  const SyncIndicator({
    super.key,
    required this.label,
    required this.state,
    this.onTap,
  });

  final String label;
  final SyncLabelState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color fg, Color bg) = switch (state) {
      SyncLabelState.synced => (HisabiIcons.cloudCheck, HisabiColors.paidInk, HisabiColors.paidFill),
      SyncLabelState.syncing => (HisabiIcons.syncing, HisabiColors.brand, HisabiColors.paidFill),
      SyncLabelState.phoneOnly => (HisabiIcons.cloudOff, HisabiColors.amberInk, HisabiColors.amberFill),
      SyncLabelState.waitingInternet => (HisabiIcons.cloudOff, HisabiColors.amberInk, HisabiColors.amberFill),
      SyncLabelState.pendingChanges => (HisabiIcons.cloudOff, HisabiColors.amberInk, HisabiColors.amberFill),
      SyncLabelState.reauthRequired => (HisabiIcons.cloudAlert, HisabiColors.criticalInk, HisabiColors.criticalFill),
      SyncLabelState.needsAttention => (HisabiIcons.cloudAlert, HisabiColors.criticalInk, HisabiColors.criticalFill),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(HisabiRadii.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(HisabiRadii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HisabiType.label.copyWith(fontSize: 12, color: fg, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ShopBar extends StatelessWidget {
  const ShopBar({
    super.key,
    required this.shopName,
    required this.syncLabel,
    required this.syncState,
    required this.eligibleReminderCount,
    required this.onSyncTap,
    required this.onBellTap,
  });

  final String shopName;
  final String syncLabel;
  final SyncLabelState syncState;
  final int eligibleReminderCount;
  final VoidCallback onSyncTap;
  final VoidCallback onBellTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: HisabiColors.paidFill,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(HisabiIcons.shop, size: 20, color: HisabiColors.brand),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                shopName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HisabiType.sectionTitle,
              ),
              const SizedBox(height: 2),
              SyncIndicator(label: syncLabel, state: syncState, onTap: onSyncTap),
            ],
          ),
        ),
        IconButton(
          onPressed: onBellTap,
          tooltip: 'Recovery reminders',
          icon: Badge(
            isLabelVisible: eligibleReminderCount > 0,
            label: Text('$eligibleReminderCount'),
            backgroundColor: HisabiColors.creditInk,
            child: const Icon(HisabiIcons.bell, size: 24, color: HisabiColors.ink),
          ),
        ),
      ],
    );
  }
}

class BalanceHero extends StatelessWidget {
  const BalanceHero({
    super.key,
    required this.title,
    required this.outstandingPaise,
    required this.summaryText,
    required this.hidden,
    required this.onToggleHidden,
    required this.onBalanceTap,
    required this.onOverdueTap,
  });

  final String title;
  final int outstandingPaise;
  final String summaryText;
  final bool hidden;
  final VoidCallback onToggleHidden;
  final VoidCallback onBalanceTap;
  final VoidCallback onOverdueTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: HisabiColors.brand,
        borderRadius: BorderRadius.circular(HisabiRadii.card),
      ),
      padding: const EdgeInsets.all(HisabiSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: HisabiType.label.copyWith(color: HisabiColors.mint, fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                onPressed: onToggleHidden,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                padding: EdgeInsets.zero,
                tooltip: hidden ? 'Show amounts' : 'Hide amounts',
                icon: Icon(
                  hidden ? HisabiIcons.eyeOff : HisabiIcons.eye,
                  size: 20,
                  color: HisabiColors.mint,
                ),
              ),
            ],
          ),
          InkWell(
            onTap: onBalanceTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: MoneyText(
                paise: outstandingPaise,
                hidden: hidden,
                style: HisabiType.amountHero,
                semanticPrefix: '$title ',
              ),
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: onOverdueTap,
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    summaryText,
                    style: HisabiType.label.copyWith(color: HisabiColors.surface.withAlpha(235)),
                  ),
                ),
                const Icon(HisabiIcons.forward, size: 18, color: HisabiColors.mint),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AgeBadge extends StatelessWidget {
  const AgeBadge({
    super.key,
    required this.bucket,
    required this.strings,
    this.ageDays,
  });

  final AgingBucket bucket;
  final HisabiStrings strings;
  final int? ageDays;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg) = switch (bucket) {
      AgingBucket.normal => (HisabiColors.muted, HisabiColors.divider.withAlpha(110)),
      AgingBucket.reminder => (HisabiColors.amberInk, HisabiColors.amberFill),
      AgingBucket.overdue => (HisabiColors.overdueInk, HisabiColors.overdueFill),
      AgingBucket.critical => (HisabiColors.criticalInk, HisabiColors.criticalFill),
      AgingBucket.settled => (HisabiColors.paidInk, HisabiColors.paidFill),
      AgingBucket.newCustomer => (HisabiColors.muted, HisabiColors.divider.withAlpha(110)),
    };
    final label = ageDays != null && bucket != AgingBucket.settled && bucket != AgingBucket.newCustomer
        ? '${strings.bucketLabel(bucket)} · ${ageDays}d'
        : strings.bucketLabel(bucket);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(HisabiRadii.pill),
      ),
      child: Text(
        label,
        style: HisabiType.label.copyWith(fontSize: 12, color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class CustomerRow extends StatelessWidget {
  const CustomerRow({
    super.key,
    required this.summary,
    required this.strings,
    required this.hidden,
    required this.onTap,
    this.onQuickCredit,
    this.showDuplicateRef = false,
  });

  final CustomerSummaryView summary;
  final HisabiStrings strings;
  final bool hidden;
  final VoidCallback onTap;
  final VoidCallback? onQuickCredit;
  final bool showDuplicateRef;

  @override
  Widget build(BuildContext context) {
    final c = summary.customer;
    final initials = c.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w.characters.first.toUpperCase())
        .join();
    final subParts = <String>[
      if (c.hint != null && c.hint!.isNotEmpty) c.hint!,
      if (showDuplicateRef || ((c.hint == null || c.hint!.isEmpty) && c.phone == null)) c.localRef,
      if (c.phone != null && c.phone!.length >= 4) '••${c.phone!.substring(c.phone!.length - 4)}',
    ];

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: HisabiColors.paidFill,
                child: Text(
                  initials.isEmpty ? '?' : initials,
                  style: HisabiType.body.copyWith(
                    color: HisabiColors.brand,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HisabiType.rowName,
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (subParts.isNotEmpty)
                          Text(
                            subParts.join(' · '),
                            style: HisabiType.label,
                          ),
                        if (summary.balancePaise > 0 && summary.ageDays != null)
                          AgeBadge(
                            bucket: summary.bucket,
                            strings: strings,
                            ageDays: summary.ageDays,
                          )
                        else if (summary.bucket == AgingBucket.settled)
                          Text(
                            strings.settledLabel,
                            style: HisabiType.label.copyWith(color: HisabiColors.paidInk),
                          )
                        else if (!summary.hasAnyHistory)
                          Text(strings.noEntriesYet, style: HisabiType.label),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (summary.balancePaise > 0)
                MoneyText(
                  paise: summary.balancePaise,
                  hidden: hidden,
                  style: HisabiType.rowAmount.copyWith(color: HisabiColors.creditInk),
                )
              else if (summary.bucket == AgingBucket.settled)
                const Icon(HisabiIcons.settled, size: 20, color: HisabiColors.paidInk)
              else
                MoneyText(paise: 0, hidden: hidden, style: HisabiType.rowAmount),
              if (onQuickCredit != null) ...[
                const SizedBox(width: 6),
                IconButton(
                  onPressed: onQuickCredit,
                  tooltip: '${strings.gaveCredit} · ${c.name}',
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  icon: const Icon(HisabiIcons.creditPlus, color: HisabiColors.creditInk, size: 22),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class MoneyPad extends StatelessWidget {
  const MoneyPad({
    super.key,
    required this.onDigit,
    required this.onDecimal,
    required this.onBackspace,
  });

  final void Function(String digit) onDigit;
  final VoidCallback onDecimal;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', 'BACK'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in keys)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                for (var i = 0; i < row.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _PadKey(
                      label: row[i],
                      onTap: () {
                        if (row[i] == 'BACK') {
                          onBackspace();
                        } else if (row[i] == '.') {
                          onDecimal();
                        } else {
                          onDigit(row[i]);
                        }
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _PadKey extends StatelessWidget {
  const _PadKey({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isBack = label == 'BACK';
    return Semantics(
      button: true,
      label: isBack ? 'Backspace' : (label == '.' ? 'Decimal point' : 'Digit $label'),
      child: Material(
        color: HisabiColors.canvas,
        borderRadius: BorderRadius.circular(HisabiRadii.control),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(HisabiRadii.control),
          child: Container(
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(HisabiRadii.control),
              border: Border.all(color: HisabiColors.divider),
            ),
            child: isBack
                ? const Icon(HisabiIcons.backspace, size: 22, color: HisabiColors.ink)
                : Text(
                    label,
                    style: HisabiType.pageTitle.copyWith(fontFeatures: HisabiType.tabular),
                  ),
          ),
        ),
      ),
    );
  }
}

class InlineNotice extends StatelessWidget {
  const InlineNotice({
    super.key,
    required this.message,
    this.isError = false,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final bool isError;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final fg = isError ? HisabiColors.criticalInk : HisabiColors.amberInk;
    final bg = isError ? HisabiColors.criticalFill : HisabiColors.amberFill;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(HisabiRadii.control),
      ),
      child: Row(
        children: [
          Icon(HisabiIcons.warning, size: 18, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: HisabiType.label.copyWith(color: fg, fontWeight: FontWeight.w600),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!, style: TextStyle(color: fg, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 36, color: HisabiColors.muted),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center, style: HisabiType.sectionTitle),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!, textAlign: TextAlign.center, style: HisabiType.label),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
