package com.example.glowhabit

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.Surface
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import com.example.glowhabit.ui.screens.GoogleSignInScreen
import com.example.glowhabit.ui.screens.JourneyHubScreen
import com.example.glowhabit.ui.screens.LoginScreen
import com.example.glowhabit.ui.screens.SignUpScreen
import com.example.glowhabit.ui.screens.SplashScreen
import com.example.glowhabit.ui.theme.GlowhabitTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            GlowhabitTheme {
                Surface(
                    modifier = Modifier.fillMaxSize(),
                    color = Color(0xFF170D28)
                ) {
                    var currentScreen by remember { mutableStateOf<AppScreen>(AppScreen.Splash) }

                    when (currentScreen) {
                        is AppScreen.Splash -> SplashScreen(
                            onGetStarted = { currentScreen = AppScreen.Login }
                        )
                        is AppScreen.Login -> LoginScreen(
                            onLoginSuccess = { currentScreen = AppScreen.Hub(0) },
                            onNavigateToSignUp = { currentScreen = AppScreen.SignUp },
                            onContinueWithGoogle = { currentScreen = AppScreen.GoogleSignIn },
                            onBack = { currentScreen = AppScreen.Splash }
                        )
                        is AppScreen.SignUp -> SignUpScreen(
                            onSignUpSuccess = { currentScreen = AppScreen.Hub(0) },
                            onNavigateToLogin = { currentScreen = AppScreen.Login },
                            onContinueWithGoogle = { currentScreen = AppScreen.GoogleSignIn },
                            onBack = { currentScreen = AppScreen.Login }
                        )
                        is AppScreen.GoogleSignIn -> GoogleSignInScreen(
                            onAccountSelected = { currentScreen = AppScreen.Hub(0) },
                            onClose = { currentScreen = AppScreen.Login }
                        )
                        is AppScreen.Hub -> JourneyHubScreen(
                            initialIndex = (currentScreen as AppScreen.Hub).index,
                            onRestart = { currentScreen = AppScreen.Splash }
                        )
                    }
                }
            }
        }
    }
}

sealed class AppScreen {
    object Splash : AppScreen()
    object Login : AppScreen()
    object SignUp : AppScreen()
    object GoogleSignIn : AppScreen()
    data class Hub(val index: Int) : AppScreen()
}
