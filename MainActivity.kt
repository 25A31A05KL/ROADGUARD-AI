package com.roadguard.ai
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
class MainActivity:ComponentActivity(){override fun onCreate(savedInstanceState:Bundle?){super.onCreate(savedInstanceState);setContent{Screen()}}}
@Composable fun Screen(){var title by remember{mutableStateOf("")};var details by remember{mutableStateOf("")};Column(Modifier.fillMaxSize().padding(24.dp),verticalArrangement=Arrangement.spacedBy(12.dp)){Text("ROADGUARD AI",style=MaterialTheme.typography.headlineMedium);Text("Report road damage");OutlinedTextField(title,{title=it},label={Text("Issue title")});OutlinedTextField(details,{details=it},label={Text("Description")});Button(onClick={/* TODO connect API, GPS and image upload */}){Text("Submit report")};Text("Starter UI: connect API, camera, GPS and login.")}}