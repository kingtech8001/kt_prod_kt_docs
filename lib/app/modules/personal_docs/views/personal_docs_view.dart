import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kt_prod_kt_docs/app/data/models/document_model.dart';
import 'package:kt_prod_kt_docs/app/modules/personal_docs/controllers/personal_docs_controller.dart';
import 'package:kt_prod_kt_docs/app/routes/app_routes.dart';
import 'package:kt_prod_kt_docs/app/widgets/app_shimmer.dart';
import 'package:kt_prod_kt_docs/app/widgets/google_drive_logo.dart';
import 'package:kt_prod_kt_docs/app/widgets/metric_card.dart';
import 'package:kt_prod_kt_docs/app/widgets/responsive_pair.dart';
import 'package:kt_prod_kt_docs/app/widgets/status_badge.dart';
import 'package:kt_prod_kt_docs/app/widgets/web_scaffold.dart';
import 'package:kt_prod_kt_docs/core/utils/app_formatters.dart';
import 'package:kt_prod_kt_docs/core/values/app_colors.dart';
import 'package:kt_prod_kt_docs/core/values/app_constants.dart';

class PersonalDocsView extends GetView<PersonalDocsController> {
  const PersonalDocsView({super.key});

  @override
  Widget build(BuildContext context) {
    return WebScaffold(
      title: 'Personal & Identity Documents Vault',
      subtitle:
          'Securely manage Aadhaar, PAN, Voter IDs, Passports, and credentials grouped by individual',
      currentRoute: AppRoutes.PERSONAL_DOCS,
      headerActions: [
        if (controller.canEdit)
          ElevatedButton.icon(
            onPressed: () => Get.toNamed(AppRoutes.UPLOAD),
            icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
            label: const Text('Upload Personal Doc'),
          ),
      ],
      body: Obx(() {
        if (controller.isLoading.value) {
          return PersonalDocsSkeletonView(
            isGridView: controller.isGridView.value,
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadPersonalDocuments(resetPage: true),
          child: CustomScrollView(
            controller: controller.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // 1. Top Filter & Metrics Container
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Person Filter Chips
                      _buildPersonFilterChips(),

                      const SizedBox(height: 16),

                      // Metrics Row (Responsive 1/2/4 Columns)
                      _buildMetricsRow(),
                    ],
                  ),
                ),
              ),

              // 2. Secondary Filter Bar (Doc Type Dropdown + Search + View Mode)
              SliverToBoxAdapter(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  color: AppColors.background,
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // Document Type Dropdown
                      _buildDocTypeDropdown(),

                      // Search Box
                      _buildSearchBox(),

                      // Grid / List Toggle
                      _buildViewModeToggle(),

                      // Counter text
                      Text(
                        '${controller.totalCount.value} documents (${controller.totalPersonsCoveredCount.value} persons)',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 3. Main Content: Grid, List, or Empty State
              if (controller.personalDocuments.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(),
                )
              else if (controller.isGridView.value)
                _buildSliverGrid()
              else
                _buildSliverList(),

              // 4. Infinite Scroll Pagination Loader / End of list indicator
              SliverToBoxAdapter(
                child: Obx(() {
                  if (controller.isLoadingMore.value) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: BottomShimmerLoader(),
                    );
                  }
                  if (!controller.hasMore.value &&
                      controller.personalDocuments.isNotEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'Showing all ${controller.personalDocuments.length} of ${controller.totalCount.value} records',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox(height: 24);
                }),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPersonFilterChips() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;
        final personList = ['All Persons', ...controller.dynamicPersons];

        final chipListView = SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: personList.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) =>
                _buildPersonChip(personList[index]),
          ),
        );

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'FILTER BY PERSON / BENEFICIARY:',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              chipListView,
            ],
          );
        }

        return Row(
          children: [
            const Text(
              'FILTER BY PERSON:',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: chipListView),
          ],
        );
      },
    );
  }

  Widget _buildPersonChip(String person) {
    final isSelected =
        controller.selectedPerson.value.toLowerCase() == person.toLowerCase();

    return InkWell(
      onTap: () => controller.onPersonSelected(person),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Center(
          child: Text(
            person,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textPrimary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricsRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final card1 = MetricCard(
          title: 'TOTAL PERSONAL DOCS',
          value: '${controller.totalDocumentsCount.value}',
          icon: Icons.badge_outlined,
          accentColor: AppColors.primary,
        );
        final card2 = MetricCard(
          title: 'PERSONS COVERED',
          value: '${controller.totalPersonsCoveredCount.value}',
          icon: Icons.people_outline,
          accentColor: AppColors.financeBlue,
        );
        final card3 = MetricCard(
          title: 'EXPIRING SOON (<60D)',
          value: '${controller.expiringSoonCount.value}',
          icon: Icons.timelapse_outlined,
          accentColor: AppColors.warning,
        );
        final card4 = MetricCard(
          title: 'EXPIRED RECORDS',
          value: '${controller.expiredCount.value}',
          icon: Icons.error_outline_rounded,
          accentColor: AppColors.error,
        );

        if (width < 600) {
          return Column(
            children: [
              card1,
              const SizedBox(height: 10),
              card2,
              const SizedBox(height: 10),
              card3,
              const SizedBox(height: 10),
              card4,
            ],
          );
        } else if (width < 950) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: card1),
                  const SizedBox(width: 14),
                  Expanded(child: card2),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: card3),
                  const SizedBox(width: 14),
                  Expanded(child: card4),
                ],
              ),
            ],
          );
        } else {
          return Row(
            children: [
              Expanded(child: card1),
              const SizedBox(width: 14),
              Expanded(child: card2),
              const SizedBox(width: 14),
              Expanded(child: card3),
              const SizedBox(width: 14),
              Expanded(child: card4),
            ],
          );
        }
      },
    );
  }

  Widget _buildDocTypeDropdown() {
    return Container(
      constraints: const BoxConstraints(
        maxWidth: AppConstants.filterControlMaxWidth,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: controller.selectedDocType.value,
          items: [
            const DropdownMenuItem(
              value: 'All Document Types',
              child: Text(
                'All Document Types',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13),
              ),
            ),
            ...controller.dynamicDocTypes.map(
              (type) => DropdownMenuItem(
                value: type,
                child: Text(
                  type,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),
          ],
          onChanged: (val) {
            if (val != null) controller.onDocTypeSelected(val);
          },
        ),
      ),
    );
  }

  Widget _buildSearchBox() {
    return Container(
      width: 240,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: TextField(
        controller: controller.searchController,
        decoration: InputDecoration(
          hintText: 'Search Aadhaar, PAN, Person...',
          hintStyle: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          prefixIcon:
              const Icon(Icons.search, size: 16, color: AppColors.textMuted),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 24, minHeight: 24),
          suffixIcon: controller.searchQuery.value.isNotEmpty
              ? InkWell(
                  onTap: controller.clearSearch,
                  child: const Icon(Icons.close,
                      size: 14, color: AppColors.textMuted),
                )
              : null,
          suffixIconConstraints:
              const BoxConstraints(minWidth: 20, minHeight: 20),
        ),
        style: const TextStyle(fontSize: 13),
        onChanged: controller.onSearchChanged,
      ),
    );
  }

  Widget _buildViewModeToggle() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              Icons.grid_view_rounded,
              size: 18,
              color: controller.isGridView.value
                  ? AppColors.primary
                  : AppColors.textMuted,
            ),
            onPressed: () => controller.toggleViewMode(true),
            tooltip: 'Grid View',
          ),
          IconButton(
            icon: Icon(
              Icons.view_list_rounded,
              size: 18,
              color: !controller.isGridView.value
                  ? AppColors.primary
                  : AppColors.textMuted,
            ),
            onPressed: () => controller.toggleViewMode(false),
            tooltip: 'List View',
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.badge_outlined,
              size: 64,
              color: AppColors.textMuted.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Personal Documents Found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Upload Aadhaar Cards, PAN Cards, Passports, or Voter IDs for individuals in your organization.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (controller.canEdit)
              ElevatedButton.icon(
                onPressed: () => Get.toNamed(AppRoutes.UPLOAD),
                icon: const Icon(Icons.upload_file, size: 16),
                label: const Text('Upload Document Now'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverGrid() {
    return SliverPadding(
      padding: const EdgeInsets.all(20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 420,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: AppConstants.personalDocumentCardHeight,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final doc = controller.personalDocuments[index];
          return _buildPersonalDocCard(doc);
        }, childCount: controller.personalDocuments.length),
      ),
    );
  }

  Widget _buildSliverList() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final doc = controller.personalDocuments[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildPersonalDocListTile(doc),
            );
          },
          childCount: controller.personalDocuments.length,
        ),
      ),
    );
  }

  Widget _buildPersonalDocCard(DocumentModel doc) {
    final meta = doc.personalMetadata;

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Icon + Person Badge + Star
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: doc.isGoogleAttachment
                          ? const Color(0xFFF0FDF4)
                          : AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(8),
                      border: doc.isGoogleAttachment
                          ? Border.all(color: const Color(0xFF86EFAC), width: 1)
                          : null,
                    ),
                    child: doc.isGoogleAttachment
                        ? const GoogleDriveLogo(size: 20)
                        : Icon(
                            doc.isPdf ? Icons.picture_as_pdf : Icons.badge_outlined,
                            color: doc.isPdf ? AppColors.error : AppColors.primary,
                            size: 20,
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        await Get.toNamed(
                          AppRoutes.PERSONAL_DOC_DETAIL,
                          arguments: doc,
                        );
                        controller.loadPersonalDocuments(resetPage: true);
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (doc.isGoogleAttachment) ...[
                                const GoogleDriveLogo(size: 14),
                                const SizedBox(width: 4),
                              ],
                              Expanded(
                                child: Text(
                                  meta?.personName ?? 'General',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: AppColors.primary,
                                    decoration: TextDecoration.underline,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            meta?.docTypeName ?? doc.subCategory,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      doc.isFavorite ? Icons.star : Icons.star_border,
                      color: doc.isFavorite
                          ? AppColors.starFilled
                          : AppColors.textMuted,
                      size: 20,
                    ),
                    onPressed: () => controller.toggleFavorite(doc),
                    tooltip: 'Favorite',
                  ),
                ],
              ),
            ),

            // Body: ID Number & Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (doc.isGoogleAttachment) ...[
                              const GoogleDriveLogo(size: 14),
                              const SizedBox(width: 5),
                            ],
                            Expanded(
                              child: InkWell(
                                onTap: () async {
                                  await Get.toNamed(
                                    AppRoutes.PERSONAL_DOC_DETAIL,
                                    arguments: doc,
                                  );
                                  controller.loadPersonalDocuments(resetPage: true);
                                },
                                child: Text(
                                  doc.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            if (doc.isGoogleAttachment) ...[
                              const SizedBox(width: 6),
                              const GoogleDriveBadge(compact: true),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (meta?.idNumber != null &&
                            meta!.idNumber!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              'ID: ${meta.idNumber!}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        if (meta?.insuranceCompany != null &&
                            meta!.insuranceCompany!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${meta.insuranceCompany!}${meta.sumInsured != null ? " • ₹${AppFormatters.formatCurrency(meta.sumInsured!)}" : ""}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),

                    // Dates & Status Badges
                    Wrap(
                      spacing: AppConstants.paddingSmall,
                      runSpacing: AppConstants.paddingSmall,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (meta?.expiryDate != null)
                          StatusBadge(
                            label: meta!.isExpired
                                ? 'EXPIRED (${AppFormatters.formatDate(meta.expiryDate!)})'
                                : 'Expires: ${AppFormatters.formatDate(meta.expiryDate!)}',
                            type: meta.isExpired
                                ? StatusBadgeType.error
                                : meta.isExpiringSoon
                                    ? StatusBadgeType.warning
                                    : StatusBadgeType.success,
                          )
                        else
                          const StatusBadge(
                            label: 'LIFETIME (NO EXPIRY)',
                            type: StatusBadgeType.success,
                          ),
                        Text(
                          AppFormatters.formatFileSize(doc.fileSize),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Action Toolbar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(12),
                ),
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Wrap(
                spacing: AppConstants.paddingSmall,
                runSpacing: AppConstants.paddingSmall,
                alignment: WrapAlignment.spaceAround,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.visibility_outlined, size: 16),
                    onPressed: () => controller.previewDocument(doc),
                    tooltip: 'Preview Document',
                  ),
                  IconButton(
                    icon: const Icon(Icons.download_outlined, size: 16),
                    onPressed: () => controller.downloadDocument(doc),
                    tooltip: 'Download Document',
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    onPressed: () async {
                      await Get.toNamed(
                        AppRoutes.PERSONAL_DOC_DETAIL,
                        arguments: doc,
                      );
                      controller.loadPersonalDocuments(resetPage: true);
                    },
                    tooltip: 'View Details',
                  ),
                  if (controller.canEdit)
                    IconButton(
                      icon: const Icon(
                        Icons.post_add_rounded,
                        size: 17,
                        color: AppColors.primary,
                      ),
                      onPressed: () => controller.openRenewDocumentDialog(doc),
                      tooltip: 'Re-upload / Upload New Version',
                    ),
                  IconButton(
                    icon: const Icon(
                      Icons.history_rounded,
                      size: 17,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => controller.openRenewalHistoryDialog(doc),
                    tooltip: 'Version & History',
                  ),
                  if (controller.canDelete)
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 16,
                        color: AppColors.error,
                      ),
                      onPressed: () => controller.confirmMoveToTrash(doc),
                      tooltip: 'Move to Trash',
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalDocListTile(DocumentModel doc) {
    final meta = doc.personalMetadata;
    final insCompany = meta?.insuranceCompany;
    final sumInsured = meta?.sumInsured;

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: ResponsivePair(
          first: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: doc.isGoogleAttachment
                      ? const Color(0xFFF0FDF4)
                      : (doc.isPdf
                            ? AppColors.error.withValues(alpha: 0.1)
                            : AppColors.primarySurface),
                  borderRadius: BorderRadius.circular(8),
                  border: doc.isGoogleAttachment
                      ? Border.all(color: const Color(0xFF86EFAC), width: 1)
                      : null,
                ),
                child: doc.isGoogleAttachment
                    ? const GoogleDriveLogo(size: 22)
                    : Icon(
                        doc.isPdf ? Icons.picture_as_pdf : Icons.badge_outlined,
                        color: doc.isPdf ? AppColors.error : AppColors.primary,
                        size: 22,
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    await Get.toNamed(
                      AppRoutes.PERSONAL_DOC_DETAIL,
                      arguments: doc,
                    );
                    controller.loadPersonalDocuments(resetPage: true);
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (doc.isGoogleAttachment) ...[
                            const GoogleDriveLogo(size: 16),
                            const SizedBox(width: 6),
                          ],
                          Expanded(
                            child: Text(
                              doc.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: AppColors.primary,
                                decoration: TextDecoration.underline,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (doc.isGoogleAttachment) ...[
                            const SizedBox(width: 6),
                            const GoogleDriveBadge(compact: true),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${meta?.personName ?? "Unknown"} • ${meta?.docTypeName ?? doc.subCategory}${meta?.idNumber != null ? " • ID: ${meta!.idNumber}" : ""}${insCompany != null && insCompany.isNotEmpty ? " • $insCompany" : ""}${sumInsured != null ? " • ₹${AppFormatters.formatCurrency(sumInsured)}" : ""} • ${AppFormatters.formatFileSize(doc.fileSize)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          second: Wrap(
            spacing: AppConstants.paddingSmall,
            runSpacing: AppConstants.paddingSmall,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (meta?.expiryDate != null)
                StatusBadge(
                  label: meta!.isExpired
                      ? 'EXPIRED'
                      : 'Exp: ${AppFormatters.formatDate(meta.expiryDate!)}',
                  type: meta.isExpired
                      ? StatusBadgeType.error
                      : meta.isExpiringSoon
                      ? StatusBadgeType.warning
                      : StatusBadgeType.success,
                )
              else
                const StatusBadge(
                  label: 'NO EXPIRY',
                  type: StatusBadgeType.success,
                ),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(
                  doc.isFavorite ? Icons.star : Icons.star_border,
                  color: doc.isFavorite
                      ? AppColors.starFilled
                      : AppColors.textMuted,
                  size: 20,
                ),
                onPressed: () => controller.toggleFavorite(doc),
                tooltip: 'Favorite',
              ),
              IconButton(
                icon: const Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
                onPressed: () async {
                  await Get.toNamed(
                    AppRoutes.PERSONAL_DOC_DETAIL,
                    arguments: doc,
                  );
                  controller.loadPersonalDocuments(resetPage: true);
                },
                tooltip: 'View Details',
              ),
              IconButton(
                icon: const Icon(Icons.visibility_outlined, size: 20),
                onPressed: () => controller.previewDocument(doc),
                tooltip: 'Preview',
              ),
              IconButton(
                icon: const Icon(Icons.download_outlined, size: 20),
                onPressed: () => controller.downloadDocument(doc),
                tooltip: 'Download',
              ),
              if (controller.canEdit)
                IconButton(
                  icon: const Icon(
                    Icons.post_add_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  onPressed: () => controller.openRenewDocumentDialog(doc),
                  tooltip: 'Re-upload / Upload New Version',
                ),
              IconButton(
                icon: const Icon(
                  Icons.history_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                onPressed: () => controller.openRenewalHistoryDialog(doc),
                tooltip: 'Version & History',
              ),
              if (controller.canDelete)
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: AppColors.error,
                  ),
                  onPressed: () => controller.confirmMoveToTrash(doc),
                  tooltip: 'Move to Trash',
                ),
            ],
          ),
        ),
      ),
    );
  }
}
