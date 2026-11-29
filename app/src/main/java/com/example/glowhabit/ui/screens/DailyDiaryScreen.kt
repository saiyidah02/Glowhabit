package com.example.glowhabit.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun DailyDiaryScreen() {
    var hydration by remember { mutableStateOf(0.7f) }
    var irritation by remember { mutableStateOf(0.3f) }

    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp)
    ) {
        item {
            Text(text = "How's your skin today?", fontSize = 22.sp, fontWeight = FontWeight.Bold, color = Color.White)
            Spacer(modifier = Modifier.height(20.dp))
            Text(text = "💧 Hydration (${(hydration * 10).toInt()}/10)", color = Color(0xFFD0C4E8), fontSize = 15.sp)
            Slider(value = hydration, onValueChange = { hydration = it }, colors = SliderDefaults.colors(thumbColor = Color.Blue, activeTrackColor = Color.Blue))
            Spacer(modifier = Modifier.height(10.dp))
            Text(text = "🔥 Irritation (${(irritation * 10).toInt()}/10)", color = Color(0xFFD0C4E8), fontSize = 15.sp)
            Slider(value = irritation, onValueChange = { irritation = it }, colors = SliderDefaults.colors(thumbColor = Color(0xFFFF9800), activeTrackColor = Color(0xFFFF9800)))
            Spacer(modifier = Modifier.height(20.dp))
            Text(text = "Tag chips", color = Color.White, fontWeight = FontWeight.Bold)
            Spacer(modifier = Modifier.height(10.dp))
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                FilterChip(selected = true, onClick = {}, label = { Text("Glowing") })
                FilterChip(selected = false, onClick = {}, label = { Text("Dry Patches") })
                FilterChip(selected = true, onClick = {}, label = { Text("T-Zone Oily") })
            }
            Spacer(modifier = Modifier.height(30.dp))
            Button(
                onClick = {},
                modifier = Modifier
                    .fillMaxWidth()
                    .height(50.dp),
                shape = RoundedCornerShape(12.dp),
                colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF6B4FA1))
            ) {
                Text(text = "Save Entry to Firestore", fontSize = 16.sp, color = Color.White)
            }
        }
    }
}
