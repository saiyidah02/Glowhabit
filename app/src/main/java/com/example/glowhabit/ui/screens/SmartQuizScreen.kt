package com.example.glowhabit.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun SmartQuizScreen() {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp)
    ) {
        Text(text = "Question 1 of 5", color = Color(0xFFFFD700), fontWeight = FontWeight.Bold)
        Spacer(modifier = Modifier.height(12.dp))
        Text(
            text = "How does your face feel 30 minutes after washing?",
            style = TextStyle(fontSize = 18.sp, fontWeight = FontWeight.Bold, color = Color.White)
        )
        Spacer(modifier = Modifier.height(20.dp))
        QuizOptionCard("A. Tight, flaky or dry (+1 Dry)")
        QuizOptionCard("B. Shiny and oily all over (+1 Oily)")
        QuizOptionCard("C. Oily on T-zone only (+1 Combo)")
        QuizOptionCard("D. Comfortable and balanced (+1 Normal)")
        Spacer(modifier = Modifier.weight(1f))
        Button(
            onClick = {},
            modifier = Modifier
                .fillMaxWidth()
                .height(50.dp),
            shape = RoundedCornerShape(12.dp),
            colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF6B4FA1))
        ) {
            Text(text = "Next Question →", fontSize = 16.sp, color = Color.White)
        }
    }
}

@Composable
fun QuizOptionCard(text: String) {
    Surface(
        modifier = Modifier
            .fillMaxWidth()
            .padding(bottom = 12.dp),
        color = Color(0xFF23143E),
        shape = RoundedCornerShape(12.dp)
    ) {
        Text(text = text, modifier = Modifier.padding(16.dp), color = Color.White, fontSize = 14.sp)
    }
}
