import 'package:flutter/material.dart';

import '../theme/orbit_theme.dart';

/// Rótulo de seção (título de grupo em listas). É um cabeçalho para leitores
/// de tela.
class OrbitSectionLabel extends StatelessWidget {
  const OrbitSectionLabel(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(
      OrbitSpace.xs,
      0,
      OrbitSpace.xs,
      OrbitSpace.sm,
    ),
    this.subtle = false,
  });

  final String text;
  final EdgeInsetsGeometry padding;

  /// Versão discreta (subgrupo, ex.: "Hoje" dentro de Recentes).
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return Padding(
      padding: padding,
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: subtle
              ? OrbitType.caption.copyWith(color: colors.contentTertiary)
              : OrbitType.label.copyWith(
                  color: colors.contentSecondary,
                  fontWeight: FontWeight.w600,
                ),
        ),
      ),
    );
  }
}

/// Lista agrupada: um bloco em `surfaceRaised`, sem borda, com linha fina
/// **entre** os itens. É o único padrão de lista do app (conectores e
/// arquivadas), no lugar de cards com contorno em cada item.
class OrbitListGroup extends StatelessWidget {
  const OrbitListGroup({
    super.key,
    required this.children,
    this.dividerIndent = OrbitSpace.lg,
  });

  final List<Widget> children;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(OrbitRadius.lg),
      child: ColoredBox(
        color: colors.surfaceRaised,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: dividerIndent,
                  color: colors.lineHairline,
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// Estado vazio sem caixa: título, explicação e (opcional) uma saída.
class OrbitEmptyState extends StatelessWidget {
  const OrbitEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.action,
  });

  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: OrbitSpace.xxxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: OrbitType.headline.copyWith(color: colors.contentPrimary),
            ),
          ),
          const SizedBox(height: OrbitSpace.xs),
          Text(
            message,
            style: OrbitType.body.copyWith(color: colors.contentSecondary),
          ),
          if (action != null) ...[
            const SizedBox(height: OrbitSpace.md),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Linha de lista única do app (barra lateral, conectores, arquivadas).
///
/// * Altura mínima de 56 (48 em [dense]); alvo de toque sempre ≥ 48.
/// * Selecionada = superfície mais clara (`surfacePressed`), sem contorno e
///   sem ✓; o estado também vai para o Semantics.
/// * Com texto grande, o [trailing] desce para baixo do conteúdo quando
///   [stackTrailingOnLargeText] é verdadeiro (botões com rótulo).
/// * [semanticLabel] substitui a leitura de título + subtítulo, para que o
///   leitor de tela anuncie a linha uma vez só.
class OrbitListRow extends StatelessWidget {
  const OrbitListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.dense = false,
    this.semanticLabel,
    this.stackTrailingOnLargeText = false,
    this.titleMaxLines = 1,
    this.padding,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool selected;
  final bool dense;
  final String? semanticLabel;
  final bool stackTrailingOnLargeText;
  final int titleMaxLines;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = OrbitColors.of(context);
    final largeText = OrbitType.usesLargeText(context);
    final stack = largeText && stackTrailingOnLargeText && trailing != null;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: largeText ? titleMaxLines + 1 : titleMaxLines,
          overflow: TextOverflow.ellipsis,
          style: OrbitType.body.copyWith(
            color: selected || subtitle != null
                ? colors.contentPrimary
                : colors.contentSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: OrbitType.caption.copyWith(color: colors.contentSecondary),
          ),
        ],
      ],
    );
    final content = semanticLabel == null
        ? text
        : ExcludeSemantics(child: text);

    final mainRow = Row(
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: OrbitSpace.md),
        ],
        Expanded(child: content),
        if (trailing != null && !stack) ...[
          const SizedBox(width: OrbitSpace.sm),
          trailing!,
        ],
      ],
    );

    Widget body = Padding(
      padding: padding ??
          EdgeInsets.symmetric(
            horizontal: OrbitSpace.lg,
            vertical: dense ? OrbitSpace.xs : OrbitSpace.sm,
          ),
      child: stack
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                mainRow,
                const SizedBox(height: OrbitSpace.xs),
                Align(alignment: Alignment.centerRight, child: trailing),
              ],
            )
          : mainRow,
    );

    body = ConstrainedBox(
      constraints: BoxConstraints(minHeight: dense ? OrbitSize.touch : 56),
      child: Align(alignment: Alignment.centerLeft, child: body),
    );

    return Semantics(
      container: true,
      selected: selected,
      button: onTap != null,
      label: semanticLabel,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          color: selected ? colors.surfacePressed : Colors.transparent,
          child: InkWell(
            onTap: onTap,
            splashFactory: NoSplash.splashFactory,
            highlightColor: colors.surfacePressed,
            hoverColor: colors.surfaceOverlay,
            focusColor: colors.surfacePressed,
            child: body,
          ),
        ),
      ),
    );
  }
}
