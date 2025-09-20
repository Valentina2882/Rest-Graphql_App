import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'graphql_config.dart';

class CountriesScreen extends StatefulWidget {
  const CountriesScreen({super.key});

  @override
  State<CountriesScreen> createState() => _CountriesScreenState();
}

class _CountriesScreenState extends State<CountriesScreen> {
  String search = '';

  static const String query = '''
    query {
      countries {
        code
        name
        emoji
      }
    }
  ''';

  @override
  Widget build(BuildContext context) {
    return GraphQLProvider(
      client: GraphQLConfig.clientToQuery(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Países (GraphQL)')),
        backgroundColor: Colors.blueGrey[50],
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Buscar país...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    search = value.trim().toLowerCase();
                  });
                },
              ),
            ),
            Expanded(
              child: Query(
                options: QueryOptions(document: gql(query)),
                builder: (result, {fetchMore, refetch}) {
                  if (result.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (result.hasException) {
                    return Center(child: Text('Error: ${result.exception.toString()}'));
                  }
                  final List countries = result.data?['countries'] ?? [];
                  final filtered = countries.where((c) =>
                    (c['name'] ?? '').toString().toLowerCase().contains(search)
                  ).toList();
                  if (filtered.isEmpty) {
                    return const Center(child: Text('No se encontraron países.'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final country = filtered[index];
                      return AnimatedOpacity(
                        opacity: 1,
                        duration: Duration(milliseconds: 300 + index * 30),
                        curve: Curves.easeIn,
                        child: Card(
                          elevation: 4,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            leading: Text(
                              country['emoji'] ?? '',
                              style: const TextStyle(fontSize: 32),
                            ),
                            title: Text(
                              country['name'] ?? '',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            subtitle: Text(
                              'Código: ${country['code']}',
                              style: const TextStyle(color: Colors.blueGrey),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
