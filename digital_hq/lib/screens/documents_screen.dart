// lib/screens/documents_screen.dart
import 'package:flutter/material.dart';

class DocumentsScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  final bool isAdmin;

  const DocumentsScreen({super.key, required this.user, required this.isAdmin});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final List<Document> _documents = [];
  final List<Document> _sharedWithMe = [];

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  void _loadDocuments() {
    // Mock documents data
    _documents.addAll([
      Document(
        id: '1',
        name: 'Employee Handbook.pdf',
        type: 'PDF',
        size: '2.4 MB',
        uploadedBy: 'HR Department',
        uploadDate: DateTime.now().subtract(const Duration(days: 5)),
        isShared: true,
      ),
      Document(
        id: '2',
        name: 'Q1 Financial Report.xlsx',
        type: 'Excel',
        size: '1.8 MB',
        uploadedBy: 'Finance Team',
        uploadDate: DateTime.now().subtract(const Duration(days: 2)),
        isShared: widget.isAdmin,
      ),
      Document(
        id: '3',
        name: 'Project Timeline.pptx',
        type: 'PowerPoint',
        size: '4.2 MB',
        uploadedBy: widget.user['name'],
        uploadDate: DateTime.now().subtract(const Duration(hours: 3)),
        isShared: false,
      ),
    ]);

    _sharedWithMe.addAll(_documents.where((doc) => doc.isShared));
  }

  void _uploadDocument() {
    // Simulate file picker and upload
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Upload Document'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_upload, size: 48, color: Colors.blue),
            SizedBox(height: 16),
            Text('File upload functionality would go here'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Document uploaded successfully!')),
              );
            },
            child: const Text('Upload'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Document Management'),
          backgroundColor: Colors.purple,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: _uploadDocument,
              tooltip: 'Upload Document',
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.folder), text: 'My Documents'),
              Tab(icon: Icon(Icons.share), text: 'Shared with Me'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // My Documents Tab
            _buildDocumentsList(_documents
                .where((doc) => doc.uploadedBy == widget.user['name'])
                .toList()),

            // Shared with Me Tab
            _buildDocumentsList(_sharedWithMe),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _uploadDocument,
          backgroundColor: Colors.purple,
          child: const Icon(Icons.upload, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildDocumentsList(List<Document> documents) {
    if (documents.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No documents found'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: documents.length,
      itemBuilder: (context, index) {
        final document = documents[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: _getFileIcon(document.type),
            title: Text(document.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${document.type} • ${document.size}'),
                Text('Uploaded by ${document.uploadedBy}'),
                Text('${_formatDate(document.uploadDate)}'),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (document.isShared)
                  const Icon(Icons.share, color: Colors.green, size: 16),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: () => _downloadDocument(document),
                  iconSize: 20,
                ),
              ],
            ),
            onTap: () => _viewDocument(document),
          ),
        );
      },
    );
  }

  Widget _getFileIcon(String type) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return const Icon(Icons.picture_as_pdf, color: Colors.red, size: 40);
      case 'excel':
        return const Icon(Icons.table_chart, color: Colors.green, size: 40);
      case 'powerpoint':
        return const Icon(Icons.slideshow, color: Colors.orange, size: 40);
      case 'word':
        return const Icon(Icons.article, color: Colors.blue, size: 40);
      default:
        return const Icon(Icons.insert_drive_file,
            color: Colors.grey, size: 40);
    }
  }

  void _downloadDocument(Document document) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Downloading ${document.name}...')),
    );
  }

  void _viewDocument(Document document) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(document.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _getFileIcon(document.type),
            const SizedBox(height: 16),
            Text('Type: ${document.type}'),
            Text('Size: ${document.size}'),
            Text('Uploaded by: ${document.uploadedBy}'),
            Text('Date: ${_formatDate(document.uploadDate)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () => _downloadDocument(document),
            child: const Text('Download'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class Document {
  final String id;
  final String name;
  final String type;
  final String size;
  final String uploadedBy;
  final DateTime uploadDate;
  final bool isShared;

  Document({
    required this.id,
    required this.name,
    required this.type,
    required this.size,
    required this.uploadedBy,
    required this.uploadDate,
    required this.isShared,
  });
}
