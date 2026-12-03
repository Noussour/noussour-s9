package com.example.smartcampus;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.widget.Button;
import android.widget.ImageView;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;

public class MainActivity extends AppCompatActivity {

    private static final int REQUETE_EDIT = 200;

    // 1. Composants graphiques
    private TextView tvBonjour, tvNom, tvFormation, tvMatricule, tvEmail;
    private ImageView imgHeader, imgProfile;
    private Button btnModifierProfil;

    // Valeurs du profil
    private String nom = "Ahmed Benali";
    private String matricule = "2026-1045";
    private String email = "ahmed@campus.dz";
    private String specialite = "Informatique";
    private String niveau = "Ingenieur 2";
    private String image = "";
    private boolean modifie = false;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        tvBonjour = findViewById(R.id.tvBonjour);
        tvNom = findViewById(R.id.tvNom);
        tvFormation = findViewById(R.id.tvFormation);
        tvMatricule = findViewById(R.id.tvMatricule);
        tvEmail = findViewById(R.id.tvEmail);
        imgHeader = findViewById(R.id.imgHeader);
        imgProfile = findViewById(R.id.imgProfile);
        btnModifierProfil = findViewById(R.id.btnModifierProfil);

        // 2. Ouvrir EditProfile en lui envoyant les valeurs actuelles
        btnModifierProfil.setOnClickListener(v -> {
            Intent intent = new Intent(MainActivity.this, EditProfile.class);
            intent.putExtra("nom", nom);
            intent.putExtra("matricule", matricule);
            intent.putExtra("email", email);
            intent.putExtra("specialite", specialite);
            intent.putExtra("niveau", niveau);
            intent.putExtra("image", image);
            startActivityForResult(intent, REQUETE_EDIT);
        });

        // Rotation de l'écran : remettre le profil modifié
        if (savedInstanceState != null && savedInstanceState.getBoolean("modifie")) {
            lireProfil(savedInstanceState);
        }
    }

    // 3. Récupérer les informations modifiées
    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);

        if (requestCode == REQUETE_EDIT
                && resultCode == Activity.RESULT_OK
                && data != null
                && data.getExtras() != null) {
            lireProfil(data.getExtras());
        }
    }

    private void lireProfil(Bundle b) {
        nom = b.getString("nom", nom);
        matricule = b.getString("matricule", matricule);
        email = b.getString("email", email);
        specialite = b.getString("specialite", specialite);
        niveau = b.getString("niveau", niveau);
        image = b.getString("image", image);
        modifie = true;
        afficherProfil();
    }

    private void afficherProfil() {
        tvBonjour.setText(getString(R.string.bonjour, nom.split(" ")[0]));
        tvNom.setText(nom);
        tvFormation.setText(getString(R.string.formation, niveau, specialite));
        tvMatricule.setText(getString(R.string.matricule, matricule));
        tvEmail.setText(email);

        if (!image.isEmpty()) {
            Uri uri = Uri.parse(image);
            imgHeader.setImageURI(uri);
            imgProfile.setImageURI(uri);
        }
    }

    @Override
    protected void onSaveInstanceState(@NonNull Bundle outState) {
        super.onSaveInstanceState(outState);
        outState.putBoolean("modifie", modifie);
        outState.putString("nom", nom);
        outState.putString("matricule", matricule);
        outState.putString("email", email);
        outState.putString("specialite", specialite);
        outState.putString("niveau", niveau);
        outState.putString("image", image);
    }
}
