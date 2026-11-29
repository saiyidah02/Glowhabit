package com.example.glowhabit.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

data class NavItem(val title: String, val icon: ImageVector, val index: Int)

@Composable
fun JourneyHubScreen(initialIndex: Int, onRestart: () -> Unit) {
    var selectedIndex by remember { mutableStateOf(initialIndex) }

    val screens = listOf<@Composable () -> Unit>(
        { HomeDashboardScreen() },
        { VanityShelfScreen() },
        { DailyDiaryScreen() },
        { SmartQuizScreen() },
        { ProPaywallScreen() },
        { DiagnosticResultScreen() },
        { ProfileScreen(onRestart) }
    )

    val navItems = listOf(
        NavItem("Home", Icons.Default.Home, 0),
        NavItem("Shelf", Icons.Default.List, 1),
        NavItem("Diary", Icons.Default.Create, 2),
        NavItem("Analysis", Icons.Default.CheckCircle, 3),
        NavItem("Pro", Icons.Default.Star, 4),
        NavItem("Result", Icons.Default.Info, 5),
        NavItem("Profile", Icons.Default.Person, 6),
    )

    Scaffold(
        topBar = {
            Surface(color = Color(0xFF1E1236)) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp, vertical = 12.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = navItems[selectedIndex].title,
                        color = Color.White,
                        fontWeight = FontWeight.Bold,
                        fontSize = 18.sp
                    )
                    IconButton(onClick = onRestart) {
                        Icon(Icons.Default.Refresh, contentDescription = "Restart Splash", tint = Color.White)
                    }
                }
            }
        },
        bottomBar = {
            NavigationBar(containerColor = Color(0xFF1E1236)) {
                navItems.forEach { item ->
                    NavigationBarItem(
                        icon = { Icon(item.icon, contentDescription = item.title) },
                        label = { Text(item.title, fontSize = 10.sp) },
                        selected = selectedIndex == item.index,
                        onClick = { selectedIndex = item.index },
                        colors = NavigationBarItemDefaults.colors(
                            selectedIconColor = Color(0xFFFFD700),
                            unselectedIconColor = Color(0xFF9A85C4),
                            selectedTextColor = Color(0xFFFFD700),
                            unselectedTextColor = Color(0xFF9A85C4),
                            indicatorColor = Color(0xFF2D1B4E)
                        )
                    )
                }
            }
        },
        containerColor = Color(0xFF170D28)
    ) { innerPadding ->
        Box(modifier = Modifier.padding(innerPadding)) {
            screens[selectedIndex]()
        }
    }
}
