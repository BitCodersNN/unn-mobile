// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import 'package:injector/injector.dart';
import 'package:unn_mobile/core/aggregators/implementations/message_reaction_service_aggregator_impl.dart';
import 'package:unn_mobile/core/aggregators/implementations/message_service_aggregator_impl.dart';
import 'package:unn_mobile/core/aggregators/interfaces/message_reaction_service_aggregator.dart';
import 'package:unn_mobile/core/aggregators/interfaces/message_service_aggregator.dart';
import 'package:unn_mobile/core/api_helpers/api_helper.dart';
import 'package:unn_mobile/core/api_helpers/implementations/host_type.dart';
import 'package:unn_mobile/core/providers/implementations/common/message_ignored_keys_provider_impl.dart';
import 'package:unn_mobile/core/providers/interfaces/common/message_ignored_keys_provider.dart';
import 'package:unn_mobile/core/services/implementations/common/message_ignore_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/dialog_search_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/dialog_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/message_fetcher_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/message_file_sender_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/message_reader_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/message_remover_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/message_sender_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/message_updater_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/reaction/message_reaction_fetcher_service_impl.dart';
import 'package:unn_mobile/core/services/implementations/dialog/message/reaction/message_reaction_mutator_service_impl.dart';
import 'package:unn_mobile/core/services/interfaces/common/logger_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/message_ignore_service.dart';
import 'package:unn_mobile/core/services/interfaces/common/storage_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/dialog_search_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/dialog_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/message_fetcher_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/message_file_sender_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/message_reader_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/message_remover_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/message_sender_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/message_updater_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/reaction/message_reaction_fetcher_service.dart';
import 'package:unn_mobile/core/services/interfaces/dialog/message/reaction/message_reaction_mutator_service.dart';

void registerChat(
  Injector injector,
  ApiHelper Function(HostType) getApiHelper,
) {
  final get = injector.get;

  injector
    ..registerSingleton<MessageIgnoredKeysProvider>(
      () => MessageIgnoredKeysProviderImpl(get<StorageService>()),
    )
    ..registerSingleton<MessageIgnoreService>(
      () => MessageIgnoreServiceImpl(get<MessageIgnoredKeysProvider>()),
    )
    ..registerSingleton<MessageReactionFetcherService>(
      () => MessageReactionFetcherServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageReactionMutatorService>(
      () => MessageReactionMutatorServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageReactionServiceAggregator>(
      () => MessageReactionServiceAggregatorImpl(
        get<MessageReactionFetcherService>(),
        get<MessageReactionMutatorService>(),
      ),
    )
    ..registerSingleton<MessageFetcherService>(
      () => MessageFetcherServiceImpl(
        get<MessageReactionServiceAggregator>(),
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageSenderService>(
      () => MessageSenderServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageUpdaterService>(
      () => MessageUpdaterServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageRemoverService>(
      () => MessageRemoverServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageFileSenderService>(
      () => MessageFileSenderServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageReaderService>(
      () => MessageReaderServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<MessageServiceAggregator>(
      () => MessageServiceAggregatorImpl(
        get<MessageFetcherService>(),
        get<MessageSenderService>(),
        get<MessageUpdaterService>(),
        get<MessageRemoverService>(),
        get<MessageFileSenderService>(),
        get<MessageReaderService>(),
      ),
    )
    ..registerSingleton<DialogService>(
      () => DialogServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    )
    ..registerSingleton<DialogSearchService>(
      () => DialogSearchServiceImpl(
        get<LoggerService>(),
        getApiHelper(HostType.unnPortal),
      ),
    );
}
