import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/event_post.dart';
import '../../models/global_event.dart';
import '../../theme/colors.dart';
import '../../services/post_service.dart';
import '../../components/buttons/filter_button.dart';
import 'dart:io';

class CreatePostScreen extends StatefulWidget {
  final GlobalEvent event;

  const CreatePostScreen({
    super.key,
    required this.event,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _contentController = TextEditingController();
  PostType _selectedType = PostType.excitement;
  PostMood _selectedMood = PostMood.excited;
  final List<String> _selectedImages = [];
  final _picker = ImagePicker();
  final _postService = PostService();
  bool _isLoading = false;

  // Campos para venda/repasse de ingressos
  final _sectorController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _askingPriceController = TextEditingController();
  final _quantityController = TextEditingController();
  String _selectedTicketType = 'Inteira';
  final List<String> _ticketTypes = ['Inteira', 'Meia', 'VIP', 'Camarote', 'Pista'];
  String? _proofImagePath;

  @override
  void dispose() {
    _contentController.dispose();
    _sectorController.dispose();
    _originalPriceController.dispose();
    _askingPriceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        setState(() {
          _selectedImages.add(image.path);
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao selecionar imagem: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (photo != null && mounted) {
        setState(() {
          _selectedImages.add(photo.path);
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao tirar foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _pickProofImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        setState(() {
          _proofImagePath = image.path;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao selecionar comprovante: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(20),
          ),
          border: Border.all(
            color: Colors.white.withAlpha(26),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.white),
              title: const Text(
                'Escolher da Galeria',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.white),
              title: const Text(
                'Tirar Foto',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitPost() async {
    if (_contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Escreva algo sobre o evento!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validar campos de ingresso se for venda/repasse
    if (_selectedType == PostType.ticketSale || _selectedType == PostType.ticketTransfer) {
      if (_sectorController.text.isEmpty ||
          _originalPriceController.text.isEmpty ||
          _askingPriceController.text.isEmpty ||
          _quantityController.text.isEmpty ||
          _proofImagePath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Preencha todos os campos do ingresso e adicione o comprovante!'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      // Criar informações do ingresso se necessário
      TicketInfo? ticketInfo;
      if (_selectedType == PostType.ticketSale || _selectedType == PostType.ticketTransfer) {
        ticketInfo = TicketInfo(
          sector: _sectorController.text,
          type: _selectedTicketType,
          originalPrice: double.parse(_originalPriceController.text),
          askingPrice: double.parse(_askingPriceController.text),
          quantity: int.parse(_quantityController.text),
          isTransfer: _selectedType == PostType.ticketTransfer,
          proofImageUrl: _proofImagePath,
        );
      }

      // Criar o post
      final post = EventPost(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        eventId: widget.event.id,
        userId: 'current_user',
        userName: 'Você',
        content: _contentController.text,
        timestamp: DateTime.now(),
        images: _selectedImages,
        type: _selectedType,
        hashtags: _generateHashtags(),
        mood: _selectedMood,
        ticketInfo: ticketInfo,
      );

      await _postService.createPost(post);
      
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao criar post: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<String> _generateHashtags() {
    final tags = <String>[];
    
    // Adiciona hashtag do evento
    final eventName = widget.event.title.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    tags.add(eventName);

    // Adiciona hashtag dos artistas
    for (final artist in widget.event.artists) {
      final artistTag = artist.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
      tags.add(artistTag);
    }

    // Adiciona hashtag do tipo de post
    tags.add(_getPostTypeLabel(_selectedType).replaceAll(' ', ''));

    // Adiciona hashtag do mood
    tags.add(_getMoodLabel(_selectedMood).replaceAll(' ', ''));

    // Adiciona hashtags específicas para venda/repasse
    if (_selectedType == PostType.ticketSale) {
      tags.add('VendaSegura');
      tags.add('Ingressos');
    } else if (_selectedType == PostType.ticketTransfer) {
      tags.add('RepasseIngresso');
      tags.add('Ingressos');
    }

    return tags;
  }

  Widget _buildTicketFields() {
    if (_selectedType != PostType.ticketSale && _selectedType != PostType.ticketTransfer) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          _selectedType == PostType.ticketSale ? 'Informações da Venda' : 'Informações do Repasse',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        // Setor
        TextField(
          controller: _sectorController,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: 'Setor',
            hintText: 'Ex: VIP, Pista, Camarote',
            hintStyle: TextStyle(color: Colors.white.withAlpha(128)),
            labelStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withAlpha(26)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withAlpha(26)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Tipo de ingresso
        DropdownButtonFormField<String>(
          value: _selectedTicketType,
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedTicketType = value);
            }
          },
          items: _ticketTypes.map((type) {
            return DropdownMenuItem(
              value: type,
              child: Text(type),
            );
          }).toList(),
          style: const TextStyle(color: Colors.white),
          dropdownColor: Colors.black,
          decoration: InputDecoration(
            labelText: 'Tipo de Ingresso',
            labelStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withAlpha(26)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withAlpha(26)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Preços
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _originalPriceController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Preço Original',
                  prefixText: 'R\$ ',
                  labelStyle: const TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.white.withAlpha(26)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.white.withAlpha(26)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                controller: _askingPriceController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Preço Pedido',
                  prefixText: 'R\$ ',
                  labelStyle: const TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.white.withAlpha(26)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.white.withAlpha(26)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Quantidade
        TextField(
          controller: _quantityController,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: 'Quantidade de Ingressos',
            labelStyle: const TextStyle(color: Colors.white70),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withAlpha(26)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withAlpha(26)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Comprovante
        Text(
          'Comprovante do Ingresso',
          style: TextStyle(
            color: Colors.white.withAlpha(179),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _pickProofImage,
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(13),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withAlpha(26),
                style: BorderStyle.solid,
              ),
            ),
            child: _proofImagePath != null
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(_proofImagePath!),
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          onPressed: () {
                            setState(() => _proofImagePath = null);
                          },
                          icon: const Icon(Icons.close, color: Colors.white),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        color: Colors.white.withAlpha(128),
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Adicionar comprovante',
                        style: TextStyle(
                          color: Colors.white.withAlpha(128),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Novo Post'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _submitPost,
              child: Text(
                'Publicar',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Informações do evento
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(13),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withAlpha(26),
                ),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      widget.event.imageUrl,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.event.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.event.formattedDateTime,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Campo de texto
            TextField(
              controller: _contentController,
              maxLines: 5,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'O que você está pensando sobre o evento?',
                hintStyle: TextStyle(color: Colors.white.withAlpha(128)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.white.withAlpha(26),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.white.withAlpha(26),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Seletor de tipo de post
            const Text(
              'Tipo de Post',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: PostType.values.map((type) => _buildTypeChip(type)).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Seletor de mood
            const Text(
              'Como você está se sentindo?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: PostMood.values.map((mood) => _buildMoodChip(mood)).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Seletor de imagens
            const Text(
              'Adicionar Fotos',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _buildImagePicker(),

            // Campos de ingresso (se aplicável)
            _buildTicketFields(),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(PostType type) {
    final isSelected = type == _selectedType;
    final color = _getTypeColor(type);
    final icon = _getTypeIcon(type);
    
    return FilterButton(
      label: _getPostTypeLabel(type),
      icon: icon,
      isSelected: isSelected,
      onTap: () => setState(() => _selectedType = type),
      activeColor: color,
    );
  }

  Widget _buildMoodChip(PostMood mood) {
    final isSelected = mood == _selectedMood;
    
    return FilterButton(
      label: _getMoodLabel(mood),
      icon: mood.moodIcon,
      isSelected: isSelected,
      onTap: () => setState(() => _selectedMood = mood),
      activeColor: mood.moodColor,
    );
  }

  Color _getTypeColor(PostType type) {
    switch (type) {
      case PostType.excitement:
        return Colors.purple;
      case PostType.review:
        return Colors.orange;
      case PostType.photo:
        return Colors.blue;
      case PostType.video:
        return Colors.red;
      case PostType.question:
        return Colors.teal;
      case PostType.update:
        return Colors.green;
      case PostType.memory:
        return Colors.indigo;
      case PostType.ticketSale:
        return Colors.green;
      case PostType.ticketTransfer:
        return Colors.blue;
    }
  }

  IconData _getTypeIcon(PostType type) {
    switch (type) {
      case PostType.excitement:
        return Icons.celebration;
      case PostType.review:
        return Icons.rate_review;
      case PostType.photo:
        return Icons.photo_camera;
      case PostType.video:
        return Icons.videocam;
      case PostType.question:
        return Icons.help;
      case PostType.update:
        return Icons.update;
      case PostType.memory:
        return Icons.memory;
      case PostType.ticketSale:
        return Icons.local_activity;
      case PostType.ticketTransfer:
        return Icons.swap_horiz;
    }
  }

  Widget _buildImagePicker() {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(13),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withAlpha(26),
        ),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(8),
        children: [
          // Botão de adicionar
          _buildAddImageButton(),
          // Imagens selecionadas
          ..._selectedImages.map((image) => _buildSelectedImage(image)),
        ],
      ),
    );
  }

  Widget _buildAddImageButton() {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(13),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.white.withAlpha(26),
          style: BorderStyle.solid,
        ),
      ),
      child: IconButton(
        onPressed: _showImageSourceDialog,
        icon: const Icon(
          Icons.add_photo_alternate_outlined,
          color: Colors.white70,
        ),
      ),
    );
  }

  Widget _buildSelectedImage(String imagePath) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        image: DecorationImage(
          image: FileImage(File(imagePath)),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 4,
            right: 4,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(128),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                iconSize: 16,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 24,
                  minHeight: 24,
                ),
                onPressed: () {
                  setState(() {
                    _selectedImages.remove(imagePath);
                  });
                },
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getPostTypeLabel(PostType type) {
    switch (type) {
      case PostType.excitement:
        return 'Expectativa';
      case PostType.review:
        return 'Review';
      case PostType.photo:
        return 'Foto';
      case PostType.video:
        return 'Vídeo';
      case PostType.question:
        return 'Pergunta';
      case PostType.update:
        return 'Atualização';
      case PostType.memory:
        return 'Memória';
      case PostType.ticketSale:
        return 'Venda de Ingresso';
      case PostType.ticketTransfer:
        return 'Repasse de Ingresso';
    }
  }

  String _getMoodLabel(PostMood mood) {
    switch (mood) {
      case PostMood.excited:
        return 'Super Animado';
      case PostMood.happy:
        return 'Feliz';
      case PostMood.neutral:
        return 'Neutro';
      case PostMood.disappointed:
        return 'Decepcionado';
      case PostMood.angry:
        return 'Irritado';
    }
  }
} 