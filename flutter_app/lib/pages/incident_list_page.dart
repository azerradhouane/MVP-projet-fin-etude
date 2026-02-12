import 'package:auth_front/services/incident_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class IncidentListPage extends StatefulWidget {
  const IncidentListPage({super.key});

  @override
  State<IncidentListPage> createState() => _IncidentListPageState();
}

class _IncidentListPageState extends State<IncidentListPage> {
  final _incidentService=IncidentService();
  List<Map<String,dynamic>> _incidents=[];
  bool _loading=true;

  @override
  void initState(){
    super.initState();
    _loadIncidents();
  }

  void _loadIncidents() async{
    setState(() => _loading=true);
    final incidents=await _incidentService.getIncidents();
    setState(() {
      _incidents=incidents;
      _loading=false;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Incidents"),),
      body: _loading?
                const Center(child: CircularProgressIndicator(),):
                _incidents.isEmpty?
                const Center(
                  child: Text(
                    "No incidents reported yet",
                    style: TextStyle(fontSize: 16,color: Colors.grey),
                  ),
                )
                :RefreshIndicator(
                  onRefresh: () async => _loadIncidents(),
                  child: ListView.builder(
                    itemCount: _incidents.length,
                    itemBuilder: (context,index){
                      final incident=_incidents[index];
                      final createdAt=DateTime.parse(incident['created_at']);
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8
                        ),
                        child: ListTile(
                          title: Text(
                            incident['description'],
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            DateFormat('MMM dd, yyyy - HH:mm').format(createdAt),
                          ),
                          trailing: Chip(
                            label: Text(incident['status']),
                            backgroundColor: incident['status']=='pending'?Colors.orange:Colors.green,
                            ),
                          leading: incident['image_url']!=null?
                                  const Icon(Icons.image,color: Colors.blue):
                                  const Icon(Icons.description)
                        ),
                      );
                  })
                )
    );
  }
  
  
}