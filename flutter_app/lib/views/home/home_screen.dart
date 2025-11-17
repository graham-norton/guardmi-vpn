import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/vpn_controller.dart';
import '../../controllers/server_controller.dart';
import '../../app/routes/app_routes.dart';
import '../../widgets/connection_button.dart';
import '../../widgets/server_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final vpnController = Get.find<VpnController>();
    final serverController = Get.find<ServerController>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFf0fff4), Color(0xFFc3ffe8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Obx(() => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${authController.currentUser?.name ?? "User"}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (authController.currentUser?.isPremium == true)
                              const Row(
                                children: [
                                  Icon(Icons.star, size: 16, color: Colors.amber),
                                  SizedBox(width: 4),
                                  Text(
                                    'Premium',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.amber,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        )),
                    IconButton(
                      icon: const Icon(Icons.logout),
                      onPressed: () => authController.signOut(),
                    ),
                  ],
                ),
              ),

              // Connection status and button
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 32),

                      // Status indicator
                      Obx(() => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  vpnController.status.isConnected
                                      ? const Color(0xFF00b59c)
                                      : vpnController.status.isConnecting
                                          ? const Color(0xFFffb818)
                                          : const Color(0xFF808080),
                                  vpnController.status.isConnected
                                      ? const Color(0xFF00907c)
                                      : vpnController.status.isConnecting
                                          ? const Color(0xFFcc9313)
                                          : const Color(0xFF666666),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              vpnController.status.displayName.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          )),

                      const SizedBox(height: 16),

                      // Current server
                      Obx(() => vpnController.currentServer != null
                          ? Text(
                              vpnController.currentServer!.displayName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : const Text(
                              'No Server Selected',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            )),

                      const SizedBox(height: 32),

                      // Connection button
                      Obx(() => ConnectionButton(
                            status: vpnController.status,
                            isLoading: vpnController.isLoading,
                            onPressed: () => vpnController.toggleConnection(),
                          )),

                      const SizedBox(height: 48),

                      // Top free servers
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Free Locations',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextButton(
                              onPressed: () => Get.toNamed(AppRoutes.servers),
                              child: const Text('See all'),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Server list
                      Obx(() {
                        final topServers = serverController.getTopFreeServers();
                        return Column(
                          children: topServers.map((server) {
                            return Obx(() => ServerTile(
                                  server: server,
                                  isSelected: vpnController.currentServer?.id == server.id,
                                  onTap: () => vpnController.selectServer(server),
                                ));
                          }).toList(),
                        );
                      }),

                      const SizedBox(height: 16),

                      // Premium upgrade banner
                      Obx(() {
                        if (authController.currentUser?.isPremium == true) {
                          return const SizedBox.shrink();
                        }

                        return GestureDetector(
                          onTap: () => Get.toNamed(AppRoutes.upgrade),
                          child: Container(
                            margin: const EdgeInsets.all(16),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF00b59c), Color(0xFF00907c)],
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 32,
                                ),
                                const SizedBox(width: 16),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Upgrade to Premium',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Unlock all servers, no ads!',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 32),
                    ],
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
