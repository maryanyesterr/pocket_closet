import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pocket_closet/criarlooks.dart';
import 'package:pocket_closet/meuslooks.dart';
import 'package:table_calendar/table_calendar.dart';

class PlanejamentoSemanal extends StatefulWidget {
  const PlanejamentoSemanal({super.key});

  @override
  State<PlanejamentoSemanal> createState() => _PlanejamentoSemanalState();
}

class _PlanejamentoSemanalState extends State<PlanejamentoSemanal> {
  CalendarFormat _formatoCalendario = CalendarFormat.week;
  DateTime _diaFocado = DateTime.now();
  DateTime? _diaSelecionado;

  @override
  void initState() {
    super.initState();
    _diaSelecionado = _diaFocado;
  }

  String _formatarDataChave(DateTime data) {
    return "${data.year}-${data.month.toString().padLeft(2, '0')}-${data.day.toString().padLeft(2, '0')}";
  }

  String _formatarDataBR(String dataInput) {
    try {
      final partes = dataInput.split('-');
      if (partes.length == 3) {
        return "${partes[2]}/${partes[1]}/${partes[0]}";
      }
      return dataInput;
    } catch (_) {
      return dataInput;
    }
  }

  Future<void> _salvarLookNoDia(
    String chaveData,
    Map<String, dynamic> look,
  ) async {
    final box = Hive.box('looksBox');
    final List<Map<String, dynamic>> pecasParaSalvar = [];

    if (look['pecas'] != null && look['pecas'] is List) {
      for (final p in look['pecas']) {
        if (p is Map) {
          pecasParaSalvar.add(Map<String, dynamic>.from(p));
        }
      }
    } else if (look['fotoBase64'] != null &&
        look['fotoBase64'].toString().isNotEmpty) {
      pecasParaSalvar.add({'tipo': 'base64', 'valor': look['fotoBase64']});
    } else if (look['imagem'] != null && look['imagem'].toString().isNotEmpty) {
      pecasParaSalvar.add({'tipo': 'asset', 'valor': look['imagem']});
    }

    await box.put(chaveData, {
      'titulo': look['titulo'] ?? 'Look Agendado',
      'pecas': pecasParaSalvar,
    });

    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Look agendado no calendário!'),
        backgroundColor: Color(0xFF4A1A94),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==================================================
  // MODAL UNIFICADO DE ADICIONAR LOOK AO DIA
  // ==================================================
  void _abrirOpcoesAgendamento(String chaveDataAtual) {
    final String dataFormatada = _formatarDataBR(chaveDataAtual);
    final bool temaEscuro = Theme.of(context).brightness == Brightness.dark;
    const Color roxoPrincipal = Color(0xFF4A1A94);
    const Color dourado = Color(0xFFF7CF43);
    final Color corTitulo =
        temaEscuro ? Colors.white : const Color(0xFF2D005C);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: temaEscuro ? const Color(0xFF1F1A2C) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (modalContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                Text(
                  "Planejar Look",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'AbrilFatface',
                    fontSize: 22,
                    color: corTitulo,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: roxoPrincipal.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: dourado, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_month,
                        color: temaEscuro ? dourado : roxoPrincipal,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        "Data selecionada: $dataFormatada",
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: corTitulo,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Opção 1: Criar Combinação na hora
                GestureDetector(
                  onTap: () async {
                    Navigator.pop(modalContext);
                    final novoLook =
                        await Navigator.push<Map<String, dynamic>>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CriarLook(),
                      ),
                    );
                    if (novoLook != null) {
                      await _salvarLookNoDia(chaveDataAtual, novoLook);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3B0A75), Color(0xFF7B2CBF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: dourado, width: 1.5),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.checkroom, size: 40, color: dourado),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Criar Combinação",
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "Monte um look do zero com peças do seu guarda-roupa.",
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Opção 2: Usar Look Pronto
                GestureDetector(
                  onTap: () async {
                    Navigator.pop(modalContext);
                    final lookEscolhido =
                        await Navigator.push<Map<String, dynamic>>(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const MeusLooks(modoSelecao: true),
                      ),
                    );
                    if (lookEscolhido != null) {
                      await _salvarLookNoDia(chaveDataAtual, lookEscolhido);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color:
                          temaEscuro ? const Color(0xFF14101D) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: dourado, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.photo_library,
                          size: 40,
                          color: temaEscuro ? dourado : roxoPrincipal,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Usar Look Pronto",
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: corTitulo,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Escolha uma combinação já salva nos seus looks.",
style: TextStyle(
fontSize: 12.5,
color: temaEscuro
? Colors.white70
: Colors.black54,
),
),
],
),
),
],
),
),
),
],
),
),
);
},
);
}
@override
Widget build(BuildContext context) {
final bool temaEscuro = Theme.of(context).brightness == Brightness.dark;
const Color roxoPrincipal = Color(0xFF4A1A94);
const Color dourado = Color(0xFFF7CF43);
final Color corTitulo =
temaEscuro ? Colors.white : const Color(0xFF2D005C);
final String chaveDataAtual = _formatarDataChave(
_diaSelecionado ?? _diaFocado,
);
final box = Hive.box('looksBox');
final dynamic dadoSalvo = box.get(chaveDataAtual);
String tituloLook = 'Look agendado para o dia:';
List<Map<String, dynamic>> pecasDoDiaAtual = [];
if (dadoSalvo is Map) {
tituloLook = dadoSalvo['titulo']?.toString() ?? tituloLook;
if (dadoSalvo['pecas'] is List) {
pecasDoDiaAtual = (dadoSalvo['pecas'] as List)
.map((e) => Map<String, dynamic>.from(e as Map))
.toList();
}
} else if (dadoSalvo is List) {
pecasDoDiaAtual = dadoSalvo
.map((e) => {'tipo': 'asset', 'valor': e.toString()})
.toList();
}
return Scaffold(
body: SafeArea(
child: SingleChildScrollView(
padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
// TOPO
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
SizedBox(
width: 56,
height: 56,
child: Image.asset("assets/imgs/logo.png"),
),
Text(
"Planejamento",
style: TextStyle(
fontFamily: 'AbrilFatface',
fontSize: 22,
color: corTitulo,
),
),
IconButton(
icon: Icon(
_formatoCalendario == CalendarFormat.week
? Icons.calendar_view_month
: Icons.calendar_view_week,
color: temaEscuro ? dourado : roxoPrincipal,
),
onPressed: () {
setState(() {
_formatoCalendario =
_formatoCalendario == CalendarFormat.week
? CalendarFormat.month
: CalendarFormat.week;
});
},
),
],
),
const SizedBox(height: 10),
// CALENDÁRIO
TableCalendar(
locale: 'pt_BR',
firstDay: DateTime.utc(2020, 1, 1),
lastDay: DateTime.utc(2030, 12, 31),
focusedDay: _diaFocado,
calendarFormat: _formatoCalendario,
selectedDayPredicate: (day) => isSameDay(_diaSelecionado, day),
onDaySelected: (selectedDay, focusedDay) {
setState(() {
_diaSelecionado = selectedDay;
_diaFocado = focusedDay;
});
},
onPageChanged: (focusedDay) => _diaFocado = focusedDay,
headerStyle: HeaderStyle(
formatButtonVisible: false,
titleCentered: true,
titleTextStyle: TextStyle(
fontSize: 16,
fontWeight: FontWeight.bold,
color: corTitulo,
),
leftChevronIcon: Icon(
Icons.arrow_back_ios,
size: 16,
color: corTitulo,
),
rightChevronIcon: Icon(
Icons.arrow_forward_ios,
size: 16,
color: corTitulo,
),
),
calendarStyle: CalendarStyle(
todayDecoration: BoxDecoration(
color: roxoPrincipal.withValues(alpha: 0.35),
shape: BoxShape.circle,
),
selectedDecoration: const BoxDecoration(
color: roxoPrincipal,
shape: BoxShape.circle,
),
selectedTextStyle: const TextStyle(
color: Colors.white,
fontWeight: FontWeight.bold,
),
defaultTextStyle: TextStyle(
color: temaEscuro ? Colors.white : Colors.black87,
),
weekendTextStyle: const TextStyle(color: Colors.redAccent),
),
),
const SizedBox(height: 24),
// TÍTULO DO DIA E BOTÃO REMOVER
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Expanded(
child: Text(
tituloLook,
style: TextStyle(
fontSize: 16,
fontWeight: FontWeight.bold,
color: corTitulo,
),
),
),
if (pecasDoDiaAtual.isNotEmpty)
IconButton(
icon: const Icon(
Icons.delete_outline,
color: Colors.redAccent,
),
tooltip: 'Remover agendamento',
onPressed: () async {
await box.delete(chaveDataAtual);
setState(() {});
},
),
],
),
const SizedBox(height: 10),
// VISUALIZAÇÃO DO LOOK AGENDADO
pecasDoDiaAtual.isEmpty
? Padding(
padding: const EdgeInsets.symmetric(vertical: 40.0),
child: Center(
child: Column(
children: [
Icon(
Icons.event_busy,
size: 50,
color: Colors.grey.shade400,
),
const SizedBox(height: 10),
const Text(
"Nenhum look planejado para esta data.",
style: TextStyle(
color: Colors.grey,
fontSize: 14,
),
),
],
),
),
)
: Container(
constraints: const BoxConstraints(maxHeight: 260),
padding: const EdgeInsets.all(16.0),
decoration: BoxDecoration(
color: temaEscuro
? const Color(0xFF1F1A2C)
: Colors.white,
borderRadius: BorderRadius.circular(20),
border: Border.all(color: dourado, width: 1.5),
),
child: GridView.builder(
shrinkWrap: true,
physics: const ClampingScrollPhysics(),
itemCount: pecasDoDiaAtual.length,
gridDelegate:
const SliverGridDelegateWithFixedCrossAxisCount(
crossAxisCount: 2,
crossAxisSpacing: 16,
mainAxisSpacing: 16,
),
itemBuilder: (context, index) {
final peca = pecasDoDiaAtual[index];
final tipo = peca['tipo'] ?? 'asset';
final valor = peca['valor'] ?? '';
if (tipo == 'base64' && valor.isNotEmpty) {
return Image.memory(
base64Decode(valor),
fit: BoxFit.contain,
errorBuilder: (_, __, ___) => const Icon(
Icons.checkroom,
size: 40,
color: Colors.grey,
),
);
}
return Image.asset(
valor,
fit: BoxFit.contain,
errorBuilder: (_, __, ___) => const Icon(
Icons.checkroom,
size: 40,
color: Colors.grey,
),
);
},
),
),
// BOTÃO PADRONIZADO AGENDAR LOOK
Center(
child: Padding(
padding: const EdgeInsets.symmetric(vertical: 20.0),
child: SizedBox(
width: double.infinity,
height: 50,
child: ElevatedButton.icon(
onPressed: () => _abrirOpcoesAgendamento(chaveDataAtual),
icon: const Icon(Icons.add, color: dourado),
label: const Text("Agendar Look"),
),
),
),
),
],
),
),
),
);
}
}