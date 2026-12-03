package com.example.smartcampus;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.widget.Button;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.RadioGroup;
import android.widget.Toast;

import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;

public class EditProfile extends AppCompatActivity {

    // 1. Déclarer les composants
    private ImageView imgEditProfile;
    private Button btnChoisirImage, btnEnregistrer;
    private EditText edtNom, edtMatricule, edtEmail;
    private RadioGroup rgSpecialite, rgNiveau;
    private Uri imageUri;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_edit_profile);

        // 1. Initialiser les composants
        imgEditProfile = findViewById(R.id.imgEditProfile);
        btnChoisirImage = findViewById(R.id.btnChoisirImage);
        edtNom = findViewById(R.id.edtNom);
        edtMatricule = findViewById(R.id.edtMatricule);
        edtEmail = findViewById(R.id.edtEmail);
        rgSpecialite = findViewById(R.id.rgSpecialite);
        rgNiveau = findViewById(R.id.rgNiveau);
        btnEnregistrer = findViewById(R.id.btnEnregistrer);

        // 2. Récupérer les informations envoyées par MainActivity
        Intent intent = getIntent();
        edtNom.setText(intent.getStringExtra("nom"));
        edtMatricule.setText(intent.getStringExtra("matricule"));
        edtEmail.setText(intent.getStringExtra("email"));
        String specialite = intent.getStringExtra("specialite");
        String niveau = intent.getStringExtra("niveau");

        // 3. Vérifier la spécialité
        if ("Informatique".equals(specialite)) {
            rgSpecialite.check(R.id.rbInfo);
        } else if ("Réseaux et systèmes".equals(specialite)) {
            rgSpecialite.check(R.id.rbReseaux);
        } else if ("Intelligence artificielle".equals(specialite)) {
            rgSpecialite.check(R.id.rbIA);
        } else if ("Développement logiciel".equals(specialite)) {
            rgSpecialite.check(R.id.rbDev);
        }

        // 4. Vérifier le niveau
        if ("Licence".equals(niveau)) {
            rgNiveau.check(R.id.rbLicence);
        } else if ("Master 2".equals(niveau)) {
            rgNiveau.check(R.id.rbMaster);
        }

        // 5. Récupérer et afficher la photo existante
        // (après une rotation : la photo choisie mais pas encore enregistrée)
        String ancienneImage = savedInstanceState != null
                ? savedInstanceState.getString("image")
                : intent.getStringExtra("image");
        if (ancienneImage != null && !ancienneImage.isEmpty()) {
            imageUri = Uri.parse(ancienneImage);
            imgEditProfile.setImageURI(imageUri);
        }

        // 6. Bouton Choisir une photo
        btnChoisirImage.setOnClickListener(v -> {
            Intent choixImage = new Intent(Intent.ACTION_OPEN_DOCUMENT);
            choixImage.addCategory(Intent.CATEGORY_OPENABLE);
            choixImage.setType("image/*");
            startActivityForResult(choixImage, 100);
        });

        // 8. Bouton Enregistrer
        btnEnregistrer.setOnClickListener(v -> {
            enregistrerProfil();
        });
    }

    // 7. Récupérer la photo sélectionnée
    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);

        if (requestCode == 100
                && resultCode == Activity.RESULT_OK
                && data != null) {
            imageUri = data.getData();

            if (imageUri != null) {
                getContentResolver().takePersistableUriPermission(
                        imageUri,
                        Intent.FLAG_GRANT_READ_URI_PERMISSION
                );
                imgEditProfile.setImageURI(imageUri);
            }
        }
    }

    private void enregistrerProfil() {
        // 8.A Récupérer les informations saisies
        String nom = edtNom.getText().toString().trim();
        String matricule = edtMatricule.getText().toString().trim();
        String email = edtEmail.getText().toString().trim();

        // 8.B Vérifier les champs obligatoires
        if (nom.isEmpty() || matricule.isEmpty() || email.isEmpty()) {
            Toast.makeText(this, "Veuillez remplir tous les champs", Toast.LENGTH_SHORT).show();
            return;
        }

        // 9. Récupérer la spécialité
        int idSpecialite = rgSpecialite.getCheckedRadioButtonId();
        if (idSpecialite == -1) {
            Toast.makeText(this, "Veuillez choisir une spécialité", Toast.LENGTH_SHORT).show();
            return;
        }

        String specialite = "";
        if (idSpecialite == R.id.rbInfo) {
            specialite = "Informatique";
        } else if (idSpecialite == R.id.rbReseaux) {
            specialite = "Réseaux et systèmes";
        } else if (idSpecialite == R.id.rbIA) {
            specialite = "Intelligence artificielle";
        } else if (idSpecialite == R.id.rbDev) {
            specialite = "Développement logiciel";
        }

        // 10. Récupérer le niveau
        int idNiveau = rgNiveau.getCheckedRadioButtonId();
        if (idNiveau == -1) {
            Toast.makeText(this, "Veuillez choisir un niveau", Toast.LENGTH_SHORT).show();
            return;
        }

        String niveau = "";
        if (idNiveau == R.id.rbLicence) {
            niveau = "Licence";
        } else if (idNiveau == R.id.rbMaster) {
            niveau = "Master 2";
        }

        // 11. Transmettre les informations à MainActivity
        Intent resultat = new Intent();
        resultat.putExtra("nom", nom);
        resultat.putExtra("matricule", matricule);
        resultat.putExtra("email", email);
        resultat.putExtra("specialite", specialite);
        resultat.putExtra("niveau", niveau);
        resultat.putExtra("image", imageUri != null ? imageUri.toString() : "");
        setResult(Activity.RESULT_OK, resultat);
        finish();
    }

    @Override
    protected void onSaveInstanceState(@NonNull Bundle outState) {
        super.onSaveInstanceState(outState);
        outState.putString("image", imageUri != null ? imageUri.toString() : "");
    }
}
