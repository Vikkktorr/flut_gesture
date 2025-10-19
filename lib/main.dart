import 'package:flutter/material.dart';

void main() {
  runApp(const GestureApp());
}

class GestureApp extends StatelessWidget {
  const GestureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gesture Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const GestureHomePage(),
    );
  }
}

class GestureHomePage extends StatefulWidget {
  const GestureHomePage({super.key});

  @override
  State<GestureHomePage> createState() => _GestureHomePageState();
}

class _GestureHomePageState extends State<GestureHomePage> with SingleTickerProviderStateMixin {
  String _message = "Попробуй жест";
  double _scale = 1.0;
  double _previousScale = 1.0;
  double _rotation = 0.0;

  List<String> _gestureHistory = [];

  Map<String, int> _gestureCounters = {
    'tap': 0,
    'doubleTap': 0,
    'longPress': 0,
    'swipe': 0,
    'scale': 0,
  };

  Color _backgroundColor = Colors.white;

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));

    _colorAnimation = ColorTween(
      begin: Colors.black,
      end: Colors.red,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _setMessage(String text) {
    setState(() {
      _message = text;

      _gestureHistory.insert(0, text);
      if (_gestureHistory.length > 5) {
        _gestureHistory.removeLast();
      }

      _animationController.forward().then((_) {
        _animationController.reverse();
      });
    });
  }

  void _updateGestureCounter(String gestureType) {
    setState(() {
      _gestureCounters[gestureType] = _gestureCounters[gestureType]! + 1;
    });
  }

  void _changeBackgroundColor(String swipeDirection) {
    setState(() {
      switch (swipeDirection) {
        case 'right':
          _backgroundColor = Colors.green[100]!;
          break;
        case 'left':
          _backgroundColor = Colors.blue[100]!;
          break;
        case 'up':
          _backgroundColor = Colors.orange[100]!;
          break;
        case 'down':
          _backgroundColor = Colors.purple[100]!;
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("GestureDetector Demo"),
      ),
      backgroundColor: _backgroundColor,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCounterItem('Тапы', _gestureCounters['tap']!),
                _buildCounterItem('Двойные', _gestureCounters['doubleTap']!),
                _buildCounterItem('Долгие', _gestureCounters['longPress']!),
                _buildCounterItem('Свайпы', _gestureCounters['swipe']!),
              ],
            ),
          ),

          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Text(
                  _message,
                  style: TextStyle(
                    fontSize: 18,
                    color: _colorAnimation.value,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              );
            },
          ),

          GestureDetector(
            onTap: () {
              _setMessage("Обычный тап");
              _updateGestureCounter('tap');
            },
            onDoubleTap: () {
              _setMessage("Двойной тап");
              _updateGestureCounter('doubleTap');
            },
            onLongPress: () {
              _setMessage("Долгое нажатие");
              _updateGestureCounter('longPress');
            },
            child: Container(
              margin: const EdgeInsets.all(10),
              height: 80,
              color: Colors.green,
              alignment: Alignment.center,
              child: const Text(
                "Тапы и долгое нажатие",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),

          GestureDetector(
            onPanUpdate: (details) {
              String direction = '';
              if (details.delta.dx > 3) {
                direction = 'right';
              } else if (details.delta.dx < -3) {
                direction = 'left';
              } else if (details.delta.dy > 3) {
                direction = 'down';
              } else if (details.delta.dy < -3) {
                direction = 'up';
              }

              if (direction.isNotEmpty) {
                _setMessage("Свайп $direction");
                _updateGestureCounter('swipe');
                _changeBackgroundColor(direction);
              }
            },
            child: Container(
              margin: const EdgeInsets.all(10),
              height: 80,
              color: Colors.orange,
              alignment: Alignment.center,
              child: const Text(
                "Свайпы",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),

          // --- Зона 3: масштабирование и поворот ---
          GestureDetector(
            onScaleStart: (details) {
              _previousScale = _scale;
            },
            onScaleUpdate: (details) {
              setState(() {
                _scale = _previousScale * details.scale;
                _rotation = details.rotation;
                _message =
                    "Масштаб: x${_scale.toStringAsFixed(2)}, Поворот: ${_rotation.toStringAsFixed(2)} рад";
                _updateGestureCounter('scale');
              });
            },
            onScaleEnd: (details) {
              _previousScale = _scale;
            },
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..scale(_scale)
                ..rotateZ(_rotation),
              child: Container(
                margin: const EdgeInsets.all(10),
                height: 100,
                color: Colors.blue,
                alignment: Alignment.center,
                child: const Text(
                  "Масштабирование и вращение",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'История жестов:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                _gestureHistory.isEmpty
                    ? const Text('Жестов еще не было')
                    : Column(
                        children: _gestureHistory
                            .asMap()
                            .entries
                            .map((entry) => Text('${entry.key + 1}. ${entry.value}'))
                            .toList(),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCounterItem(String label, int count) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
        Text(
          '$count',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
      ],
    );
  }
}