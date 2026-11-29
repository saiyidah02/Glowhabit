package com.example.glowhabit.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.PersonAdd
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun GoogleSignInScreen(onAccountSelected: () -> Unit, onClose: () -> Unit) {
    Surface(
        modifier = Modifier.fillMaxSize(),
        color = Color.White
    ) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(24.dp),
            verticalArrangement = Arrangement.SpaceBetween
        ) {
            Column {
                // Top Bar with Close (X) button
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "Sign in with Google",
                        style = TextStyle(fontSize = 14.sp, color = Color.Gray)
                    )
                    IconButton(onClick = onClose) {
                        Icon(
                            imageVector = Icons.Default.Close,
                            contentDescription = "Close",
                            tint = Color.DarkGray
                        )
                    }
                }

                Spacer(modifier = Modifier.height(16.dp))

                // Google Logo text simulation (G-o-o-g-l-e)
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text(text = "G", style = TextStyle(fontSize = 28.sp, fontWeight = FontWeight.Bold, color = Color(0xFF4285F4)))
                    Text(text = "o", style = TextStyle(fontSize = 28.sp, fontWeight = FontWeight.Bold, color = Color(0xFFEA4335)))
                    Text(text = "o", style = TextStyle(fontSize = 28.sp, fontWeight = FontWeight.Bold, color = Color(0xFFFBBC05)))
                    Text(text = "g", style = TextStyle(fontSize = 28.sp, fontWeight = FontWeight.Bold, color = Color(0xFF4285F4)))
                    Text(text = "l", style = TextStyle(fontSize = 28.sp, fontWeight = FontWeight.Bold, color = Color(0xFF34A853)))
                    Text(text = "e", style = TextStyle(fontSize = 28.sp, fontWeight = FontWeight.Bold, color = Color(0xFFEA4335)))
                }

                Spacer(modifier = Modifier.height(20.dp))

                Text(
                    text = "Choose an account",
                    style = TextStyle(
                        fontSize = 26.sp,
                        fontWeight = FontWeight.Bold,
                        color = Color(0xFF202124)
                    )
                )
                Spacer(modifier = Modifier.height(4.dp))
                Text(
                    text = "to continue to GlowHabit",
                    style = TextStyle(
                        fontSize = 15.sp,
                        color = Color(0xFF5f6368)
                    )
                )

                Spacer(modifier = Modifier.height(30.dp))

                // Account Item 1: Aisha Rahman
                GoogleAccountItem(
                    initial = "A",
                    avatarBg = Color(0xFFD2E3FC),
                    avatarText = Color(0xFF1967D2),
                    name = "Aisha Rahman",
                    email = "aisha.rahman@gmail.com",
                    onClick = onAccountSelected
                )

                HorizontalDivider(color = Color(0xFFE8EAED), thickness = 1.dp)

                // Account Item 2: Daniel Lee
                GoogleAccountItem(
                    initial = "D",
                    avatarBg = Color(0xFFE8F0FE),
                    avatarText = Color(0xFF1967D2),
                    name = "Daniel Lee",
                    email = "daniel.lee@gmail.com",
                    onClick = onAccountSelected
                )

                HorizontalDivider(color = Color(0xFFE8EAED), thickness = 1.dp)

                // Use another account
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable(onClick = onAccountSelected)
                        .padding(vertical = 16.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Box(
                        modifier = Modifier
                            .size(40.dp)
                            .clip(CircleShape)
                            .background(Color(0xFFF1F3F4)),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Default.PersonAdd,
                            contentDescription = null,
                            tint = Color(0xFF5F6368),
                            modifier = Modifier.size(20.dp)
                        )
                    }
                    Spacer(modifier = Modifier.width(16.dp))
                    Text(
                        text = "Use another account",
                        style = TextStyle(
                            fontSize = 15.sp,
                            fontWeight = FontWeight.Medium,
                            color = Color(0xFF202124)
                        )
                    )
                }

                HorizontalDivider(color = Color(0xFFE8EAED), thickness = 1.dp)
            }

            // Footer and Disclaimer
            Column {
                Text(
                    text = buildAnnotatedString {
                        append("To continue, Google will share your name, email address, and profile picture with GlowHabit. See GlowHabit's ")
                        withStyle(style = SpanStyle(color = Color(0xFF1A73E8))) {
                            append("Privacy Policy")
                        }
                        append(" and ")
                        withStyle(style = SpanStyle(color = Color(0xFF1A73E8))) {
                            append("Terms of Service")
                        }
                        append(".")
                    },
                    style = TextStyle(fontSize = 12.sp, color = Color(0xFF5F6368), lineHeight = 16.sp)
                )

                Spacer(modifier = Modifier.height(24.dp))

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Text(text = "English (US)", style = TextStyle(fontSize = 12.sp, color = Color(0xFF5F6368)))
                    Row(horizontalArrangement = Arrangement.spacedBy(16.dp)) {
                        Text(text = "Help", style = TextStyle(fontSize = 12.sp, color = Color(0xFF5F6368)))
                        Text(text = "Privacy", style = TextStyle(fontSize = 12.sp, color = Color(0xFF5F6368)))
                        Text(text = "Terms", style = TextStyle(fontSize = 12.sp, color = Color(0xFF5F6368)))
                    }
                }
            }
        }
    }
}

@Composable
fun GoogleAccountItem(
    initial: String,
    avatarBg: Color,
    avatarText: Color,
    name: String,
    email: String,
    onClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
            .padding(vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Box(
            modifier = Modifier
                .size(40.dp)
                .clip(CircleShape)
                .background(avatarBg),
            contentAlignment = Alignment.Center
        ) {
            Text(
                text = initial,
                style = TextStyle(
                    fontSize = 18.sp,
                    fontWeight = FontWeight.Bold,
                    color = avatarText
                )
            )
        }
        Spacer(modifier = Modifier.width(16.dp))
        Column {
            Text(
                text = name,
                style = TextStyle(
                    fontSize = 15.sp,
                    fontWeight = FontWeight.SemiBold,
                    color = Color(0xFF202124)
                )
            )
            Spacer(modifier = Modifier.height(2.dp))
            Text(
                text = email,
                style = TextStyle(
                    fontSize = 13.sp,
                    color = Color(0xFF5F6368)
                )
            )
        }
    }
}
