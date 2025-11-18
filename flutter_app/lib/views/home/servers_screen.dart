import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/vpn_controller.dart';
import '../../controllers/server_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/server_tile.dart';
import '../../app/routes/app_routes.dart';

class ServersScreen extends StatelessWidget {
  const ServersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vpnController = Get.find<VpnController>();
    final serverController = Get.find<ServerController>();
    final authController = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Server'),
        actions: [
          TextButton.icon(
            onPressed: () => Get.toNamed(AppRoutes.upgrade),
            icon: const Icon(Icons.star, color: Colors.amber),
            label: const Text('Upgrade'),
          ),
        ],
      ),
      body: Obx(() {
        if (serverController.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: serverController.refreshServers,
          child: ListView(
            children: [
              // Free Servers Section
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Free Locations',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ...serverController.freeServers.map((server) {
                return Obx(() => ServerTile(
                      server: server,
                      isSelected: vpnController.currentServer?.id == server.id,
                      onTap: () {
                        vpnController.selectServer(server, reconnect: true);
                        Get.back();
                      },
                    ));
              }),

              const SizedBox(height: 24),

              // Premium Servers Section
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Text(
                      'Premium Locations',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star, size: 14, color: Colors.amber),
                          SizedBox(width: 4),
                          Text(
                            'PREMIUM',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ...serverController.premiumServers.map((server) {
                final isPremium = authController.currentUser?.isPremium ?? false;
                return Obx(() => ServerTile(
                      server: server,
                      isSelected: vpnController.currentServer?.id == server.id,
                      showLock: !isPremium,
                      onTap: () {
                        if (isPremium) {
                          vpnController.selectServer(server, reconnect: true);
                          Get.back();
                        } else {
                          Get.dialog(
                            AlertDialog(
                              title: const Text('Premium Required'),
                              content: const Text(
                                'This server is only available for premium users. Upgrade now to access all servers!',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Get.back(),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Get.back();
                                    Get.toNamed(AppRoutes.upgrade);
                                  },
                                  child: const Text('Upgrade'),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                    ));
              }),

              const SizedBox(height: 32),
            ],
          ),
        );
      }),
    );
  }
}
