import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/theme/app_theme.dart';

class ApiKeysPage extends StatefulWidget {
  const ApiKeysPage({super.key});

  @override
  State<ApiKeysPage> createState() => _ApiKeysPageState();
}

class _ApiKeysPageState extends State<ApiKeysPage> {
  final _secureStorage = getIt<SecureStorageService>();
  final _tmdbController = TextEditingController();
  final _googleBooksController = TextEditingController();
  
  bool _isLoading = true;
  bool _isSaving = false;
  bool _showTmdbKey = false;
  bool _showGoogleBooksKey = false;

  @override
  void initState() {
    super.initState();
    _loadApiKeys();
  }

  Future<void> _loadApiKeys() async {
    setState(() => _isLoading = true);
    
    try {
      final tmdbKey = await _secureStorage.getTmdbApiKey();
      final googleBooksKey = await _secureStorage.getGoogleBooksApiKey();
      
      if (mounted) {
        _tmdbController.text = tmdbKey ?? '';
        _googleBooksController.text = googleBooksKey ?? '';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading API keys: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveApiKeys() async {
    setState(() => _isSaving = true);
    
    try {
      if (_tmdbController.text.isNotEmpty) {
        await _secureStorage.setTmdbApiKey(_tmdbController.text.trim());
      } else {
        await _secureStorage.deleteTmdbApiKey();
      }
      
      if (_googleBooksController.text.isNotEmpty) {
        await _secureStorage.setGoogleBooksApiKey(_googleBooksController.text.trim());
      } else {
        await _secureStorage.deleteGoogleBooksApiKey();
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('API keys saved successfully'),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving API keys: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _tmdbController.dispose();
    _googleBooksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.gray1,
      appBar: AppBar(
        backgroundColor: AppTheme.gray2,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.gray13),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'API Keys',
          style: TextStyle(
            color: AppTheme.gray13,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (!_isLoading)
            TextButton(
              onPressed: _isSaving ? null : _saveApiKeys,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(AppTheme.accentBlue),
                      ),
                    )
                  : const Text(
                      'Save',
                      style: TextStyle(
                        color: AppTheme.accentBlue,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildInfoCard(),
                const SizedBox(height: 24),
                _buildApiKeySection(
                  title: 'TMDB API Key',
                  description: 'Required for searching movies and TV shows',
                  controller: _tmdbController,
                  showKey: _showTmdbKey,
                  onToggleVisibility: () => setState(() => _showTmdbKey = !_showTmdbKey),
                  helpUrl: 'https://www.themoviedb.org/settings/api',
                  helpText: 'Get your TMDB API key',
                ),
                const SizedBox(height: 24),
                _buildApiKeySection(
                  title: 'Google Books API Key',
                  description: 'Optional - enhances book search results',
                  controller: _googleBooksController,
                  showKey: _showGoogleBooksKey,
                  onToggleVisibility: () => setState(() => _showGoogleBooksKey = !_showGoogleBooksKey),
                  helpUrl: 'https://console.cloud.google.com/apis/credentials',
                  helpText: 'Get your Google Books API key',
                ),
              ],
            ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        border: Border.all(color: AppTheme.accentBlue.withOpacity(0.3)),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.info_outline,
            color: AppTheme.accentBlue,
            size: 24,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'API keys are stored securely on your device and are never shared.',
              style: TextStyle(
                color: AppTheme.gray12,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApiKeySection({
    required String title,
    required String description,
    required TextEditingController controller,
    required bool showKey,
    required VoidCallback onToggleVisibility,
    required String helpUrl,
    required String helpText,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.gray13,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              color: AppTheme.gray9,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            obscureText: !showKey,
            style: const TextStyle(color: AppTheme.gray13),
            decoration: InputDecoration(
              hintText: 'Enter API key',
              hintStyle: const TextStyle(color: AppTheme.gray7),
              filled: true,
              fillColor: AppTheme.gray2,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                borderSide: BorderSide.none,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  showKey ? Icons.visibility_off : Icons.visibility,
                  color: AppTheme.gray9,
                ),
                onPressed: onToggleVisibility,
              ),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: helpUrl));
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('URL copied to clipboard'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: Row(
              children: [
                const Icon(
                  Icons.help_outline,
                  color: AppTheme.accentBlue,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  helpText,
                  style: const TextStyle(
                    color: AppTheme.accentBlue,
                    fontSize: 14,
                    decoration: TextDecoration.underline,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.copy,
                  color: AppTheme.accentBlue,
                  size: 14,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

