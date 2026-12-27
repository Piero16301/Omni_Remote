import 'package:expressive_kit/expressive_kit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:omni_remote/app/app.dart';
import 'package:omni_remote/connection/connection.dart';
import 'package:omni_remote/l10n/l10n.dart';

class ConnectionView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final connectionStatus = context.select<AppCubit, BrokerConnectionStatus>(
      (cubit) => cubit.state.brokerConnectionStatus,
    );

    return BlocBuilder<ConnectionCubit, ConnectionState>(
      builder: (context, state) {
        String statusText;
        Color statusColor;
        List<List<dynamic>> icon;

        switch (connectionStatus) {
          case BrokerConnectionStatus.connected:
            statusText = l10n.connectionStatusConnected;
            statusColor = Colors.green;
            icon = HugeIcons.strokeRoundedCheckmarkCircle02;
          case BrokerConnectionStatus.disconnected:
            statusText = l10n.connectionStatusDisconnected;
            statusColor = Colors.red;
            icon = HugeIcons.strokeRoundedCancelCircle;
          case BrokerConnectionStatus.connecting:
            statusText = l10n.connectionStatusConnecting;
            statusColor = Colors.orange;
            icon = HugeIcons.strokeRoundedLink01;
          case BrokerConnectionStatus.disconnecting:
            statusText = l10n.connectionStatusDisconnecting;
            statusColor = Colors.grey;
            icon = HugeIcons.strokeRoundedLink01;
        }

        return Scaffold(
          appBar: ExpressiveTopAppBar(
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: ExpressiveIconButton.circle(
                icon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedArrowLeft01,
                  strokeWidth: 2,
                ),
                onPressed: () => context.pop(),
              ),
            ),
            title: Text(
              l10n.connectionAppBarTitle,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          body: AppMaxWidthContainer(
            child: Form(
              key: state.formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 8,
                  bottom: 120,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExpressiveTextFormField.filled(
                      initialValue: state.brokerUrl,
                      onChanged: context
                          .read<ConnectionCubit>()
                          .changeBrokerUrl,
                      labelText: l10n.connectionUrlLabel,
                      hintText: l10n.connectionUrlHint,
                      prefixIcon: const HugeIcon(
                        icon: HugeIcons.strokeRoundedLink01,
                        strokeWidth: 2,
                      ),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.connectionFieldErrorEmpty;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    ExpressiveTextFormField.filled(
                      initialValue: state.brokerPort,
                      onChanged: context
                          .read<ConnectionCubit>()
                          .changeBrokerPort,
                      labelText: l10n.connectionPortLabel,
                      hintText: l10n.connectionPortHint,
                      prefixIcon: const HugeIcon(
                        icon: HugeIcons.strokeRoundedGps01,
                        strokeWidth: 2,
                      ),
                      keyboardType: TextInputType.number,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.connectionFieldErrorEmpty;
                        }
                        final port = int.tryParse(value.trim());
                        if (port == null || port < 1 || port > 65535) {
                          return l10n.connectionPortErrorInvalid;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    ExpressiveTextFormField.filled(
                      initialValue: state.brokerUsername,
                      onChanged: context
                          .read<ConnectionCubit>()
                          .changeBrokerUsername,
                      labelText: l10n.connectionUsernameLabel,
                      hintText: l10n.connectionUsernameHint,
                      prefixIcon: const HugeIcon(
                        icon: HugeIcons.strokeRoundedUser,
                        strokeWidth: 2,
                      ),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.connectionFieldErrorEmpty;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    ExpressiveTextFormField.filled(
                      initialValue: state.brokerPassword,
                      onChanged: context
                          .read<ConnectionCubit>()
                          .changeBrokerPassword,
                      labelText: l10n.connectionPasswordLabel,
                      hintText: l10n.connectionPasswordHint,
                      prefixIcon: const HugeIcon(
                        icon: HugeIcons.strokeRoundedLockPassword,
                        strokeWidth: 2,
                      ),
                      obscureText: true,
                      showPasswordToggle: true,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.connectionFieldErrorEmpty;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    ExpressiveButton.filled(
                      onPressed:
                          (connectionStatus.isConnecting ||
                              connectionStatus.isDisconnecting)
                          ? null
                          : () async => await context
                                .read<ConnectionCubit>()
                                .saveAndConnect(context: context),
                      label: l10n.connectionSaveAndConnectButton,
                      isExpanded: true,
                      size: ExpressiveButtonSize.large,
                    ),
                    if (state.brokerUrl.isNotEmpty &&
                        state.brokerPort.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: ExpressiveCard(
                          margin: EdgeInsets.zero,
                          padding: const EdgeInsets.all(20),
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHigh,
                          child: Column(
                            spacing: 12,
                            children: [
                              ExpressiveBadge(
                                size: 56,
                                iconSize: 32,
                                backgroundColor: statusColor.withValues(
                                  alpha: 0.15,
                                ),
                                foregroundColor: statusColor,
                                icon: HugeIcon(
                                  icon: icon,
                                  color: statusColor,
                                  size: 32,
                                ),
                              ),
                              Text(
                                statusText,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: statusColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              Row(
                                spacing: 8,
                                children: [
                                  const HugeIcon(
                                    icon: HugeIcons.strokeRoundedLink01,
                                  ),
                                  Expanded(
                                    child: Text(
                                      state.brokerUrl,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                spacing: 8,
                                children: [
                                  const HugeIcon(
                                    icon: HugeIcons.strokeRoundedGps01,
                                  ),
                                  Text(
                                    state.brokerPort,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge,
                                  ),
                                ],
                              ),
                              if (connectionStatus.isConnected)
                                ExpressiveButton.outlined(
                                  onPressed: connectionStatus.isConnected
                                      ? () => context
                                            .read<ConnectionCubit>()
                                            .disconnectBroker(context: context)
                                      : null,
                                  icon: const HugeIcon(
                                    icon: HugeIcons.strokeRoundedCancelCircle,
                                    strokeWidth: 2,
                                  ),
                                  label: l10n.connectionDisconnectButton,
                                  isExpanded: true,
                                  size: ExpressiveButtonSize.large,
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
