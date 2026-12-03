package com.example.smartcampus;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;
import static org.robolectric.Shadows.shadowOf;

import android.app.Activity;
import android.content.ComponentName;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.drawable.BitmapDrawable;
import android.net.Uri;
import android.os.Looper;
import android.view.View;
import android.view.ViewGroup;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.RadioGroup;
import android.widget.TextView;

import org.junit.Before;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.robolectric.Robolectric;
import org.robolectric.RobolectricTestRunner;
import org.robolectric.android.controller.ActivityController;
import org.robolectric.annotation.Config;
import org.robolectric.annotation.GraphicsMode;
import org.robolectric.shadows.ShadowActivity;
import org.robolectric.shadows.ShadowToast;

import java.io.File;
import java.io.FileOutputStream;

@RunWith(RobolectricTestRunner.class)
@Config(sdk = 34, qualifiers = "w411dp-h891dp-xhdpi")
@GraphicsMode(GraphicsMode.Mode.NATIVE)
public class SmartCampusTest {

    private Uri photo;

    @Before
    public void creerPhoto() throws Exception {
        Bitmap b = Bitmap.createBitmap(200, 200, Bitmap.Config.ARGB_8888);
        b.eraseColor(Color.rgb(16, 160, 110));
        File f = File.createTempFile("photo", ".png");
        try (FileOutputStream out = new FileOutputStream(f)) {
            b.compress(Bitmap.CompressFormat.PNG, 100, out);
        }
        photo = Uri.fromFile(f);
    }

    @Test
    public void accueil_afficheLeProfilParDefaut() throws Exception {
        MainActivity a = ouvrirAccueil();
        assertEquals("Ahmed Benali", texte(a, R.id.tvNom));
        assertEquals("Ingenieur 2 Informatique – Soft", texte(a, R.id.tvFormation));
        assertEquals("Matricule : 2026-1045", texte(a, R.id.tvMatricule));
        assertEquals("ahmed@campus.dz", texte(a, R.id.tvEmail));
        capture(a, "01_accueil.png");
        float dp = a.getResources().getDisplayMetrics().density;
        for (int id : new int[]{R.id.btnRobotique, R.id.btnIA, R.id.btnReseaux,
                R.id.btnCloud, R.id.btnMobile, R.id.btnSecurite}) {
            assertEquals(Math.round(85 * dp), a.findViewById(id).getHeight());
        }
        assertEquals(Math.round(55 * dp), a.findViewById(R.id.btnNotes).getHeight());
    }

    @Test
    public void modifier_envoieLesValeursAEditProfile() throws Exception {
        MainActivity a = ouvrirAccueil();
        a.findViewById(R.id.btnModifierProfil).performClick();
        Intent i = shadowOf(a).getNextStartedActivity();
        assertEquals(new ComponentName(a, EditProfile.class), i.getComponent());
        assertEquals("Ahmed Benali", i.getStringExtra("nom"));
        assertEquals("2026-1045", i.getStringExtra("matricule"));
        assertEquals("ahmed@campus.dz", i.getStringExtra("email"));
        assertEquals("Informatique", i.getStringExtra("specialite"));
        assertEquals("", i.getStringExtra("image"));

        EditProfile e = Robolectric.buildActivity(EditProfile.class, i).setup().get();
        assertEquals("Ahmed Benali", texte(e, R.id.edtNom));
        assertEquals(R.id.rbInfo, coche(e, R.id.rgSpecialite));
        assertEquals("Ingenieur 2 n'est pas propose", -1, coche(e, R.id.rgNiveau));
        capture(e, "02_edit_profile.png");
    }

    @Test
    public void champsVides_refuses() {
        for (int champ : new int[]{R.id.edtNom, R.id.edtMatricule, R.id.edtEmail}) {
            EditProfile e = ouvrirEdition("Informatique", "Licence", "");
            ((EditText) e.findViewById(champ)).setText("   ");
            refuse(e, "Veuillez remplir tous les champs");
        }
    }

    @Test
    public void specialiteManquante_refusee() {
        refuse(ouvrirEdition("", "Licence", ""), "Veuillez choisir une spécialité");
    }

    @Test
    public void niveauManquant_refuse() {
        refuse(ouvrirEdition("Informatique", "Ingenieur 2", ""), "Veuillez choisir un niveau");
    }

    @Test
    public void tousLesChoix_relusEtRenvoyes() {
        String[] specialites = {"Informatique", "Réseaux et systèmes",
                "Intelligence artificielle", "Développement logiciel"};
        int[] boutons = {R.id.rbInfo, R.id.rbReseaux, R.id.rbIA, R.id.rbDev};
        String[] niveaux = {"Licence", "Master 2"};
        int[] boutonsNiveau = {R.id.rbLicence, R.id.rbMaster};
        for (int s = 0; s < 4; s++) {
            for (int n = 0; n < 2; n++) {
                EditProfile e = ouvrirEdition(specialites[s], niveaux[n], "");
                assertEquals(boutons[s], coche(e, R.id.rgSpecialite));
                assertEquals(boutonsNiveau[n], coche(e, R.id.rgNiveau));
                e.findViewById(R.id.btnEnregistrer).performClick();
                Intent r = shadowOf(e).getResultIntent();
                assertEquals(specialites[s], r.getStringExtra("specialite"));
                assertEquals(niveaux[n], r.getStringExtra("niveau"));
            }
        }
    }

    @Test
    public void photo_choisieAfficheeEtGardeeApresRotation() {
        Intent i = extras("Informatique", "Licence", "");
        ActivityController<EditProfile> c = Robolectric.buildActivity(EditProfile.class, i).setup();
        c.get().findViewById(R.id.btnChoisirImage).performClick();
        ShadowActivity.IntentForResult demande = shadowOf(c.get()).getNextStartedActivityForResult();
        assertEquals(Intent.ACTION_OPEN_DOCUMENT, demande.intent.getAction());
        assertEquals("image/*", demande.intent.getType());
        assertTrue(demande.intent.hasCategory(Intent.CATEGORY_OPENABLE));
        assertEquals(100, demande.requestCode);

        repondre(c.get(), demande, new Intent().setData(photo));
        assertEquals(200, largeurImage(c.get(), R.id.imgEditProfile));
        assertTrue(c.get().getContentResolver().getPersistedUriPermissions().stream()
                .anyMatch(p -> p.getUri().equals(photo) && p.isReadPermission()));

        c.recreate();
        assertEquals(200, largeurImage(c.get(), R.id.imgEditProfile));
    }

    @Test
    public void choixPhotoAnnule_neChangeRien() {
        EditProfile e = ouvrirEdition("Informatique", "Licence", "");
        e.findViewById(R.id.btnChoisirImage).performClick();
        shadowOf(e).receiveResult(shadowOf(e).getNextStartedActivityForResult().intent,
                Activity.RESULT_CANCELED, null);
        e.findViewById(R.id.btnEnregistrer).performClick();
        assertEquals("", shadowOf(e).getResultIntent().getStringExtra("image"));
    }

    @Test
    public void allerRetour_metAJourLAccueilEtSurvitALaRotation() throws Exception {
        ActivityController<MainActivity> c = Robolectric.buildActivity(MainActivity.class).setup();
        c.get().findViewById(R.id.btnModifierProfil).performClick();
        ShadowActivity.IntentForResult versEdit = shadowOf(c.get()).getNextStartedActivityForResult();

        EditProfile e = Robolectric.buildActivity(EditProfile.class, versEdit.intent).setup().get();
        ((EditText) e.findViewById(R.id.edtNom)).setText("Mohamed Benalia");
        ((EditText) e.findViewById(R.id.edtMatricule)).setText("2026-2000");
        ((EditText) e.findViewById(R.id.edtEmail)).setText("mohamed@campus.dz");
        ((RadioGroup) e.findViewById(R.id.rgSpecialite)).check(R.id.rbDev);
        ((RadioGroup) e.findViewById(R.id.rgNiveau)).check(R.id.rbMaster);
        e.findViewById(R.id.btnChoisirImage).performClick();
        repondre(e, shadowOf(e).getNextStartedActivityForResult(), new Intent().setData(photo));
        capture(e, "03_edit_rempli.png");
        e.findViewById(R.id.btnEnregistrer).performClick();
        assertTrue(e.isFinishing());
        assertEquals(Activity.RESULT_OK, shadowOf(e).getResultCode());

        repondre(c.get(), versEdit, shadowOf(e).getResultIntent());
        verifierProfilModifie(c.get());
        capture(c.get(), "04_accueil_modifie.png");

        c.recreate();
        verifierProfilModifie(c.get());
    }

    @Test
    public void retourSansEnregistrer_neChangeRien() throws Exception {
        MainActivity a = ouvrirAccueil();
        a.findViewById(R.id.btnModifierProfil).performClick();
        shadowOf(a).receiveResult(shadowOf(a).getNextStartedActivityForResult().intent,
                Activity.RESULT_CANCELED, null);
        assertEquals("Ahmed Benali", texte(a, R.id.tvNom));
        assertEquals("Ingenieur 2 Informatique – Soft", texte(a, R.id.tvFormation));
    }

    // ---- outils ----

    private MainActivity ouvrirAccueil() {
        return Robolectric.buildActivity(MainActivity.class).setup().get();
    }

    private Intent extras(String specialite, String niveau, String image) {
        return new Intent().putExtra("nom", "Ahmed Benali").putExtra("matricule", "2026-1045")
                .putExtra("email", "ahmed@campus.dz").putExtra("specialite", specialite)
                .putExtra("niveau", niveau).putExtra("image", image);
    }

    private EditProfile ouvrirEdition(String specialite, String niveau, String image) {
        return Robolectric.buildActivity(EditProfile.class, extras(specialite, niveau, image))
                .setup().get();
    }

    private void refuse(EditProfile e, String message) {
        e.findViewById(R.id.btnEnregistrer).performClick();
        shadowOf(Looper.getMainLooper()).idle();
        assertEquals(message, ShadowToast.getTextOfLatestToast());
        assertFalse(e.isFinishing());
        assertNull(shadowOf(e).getResultIntent());
    }

    private void repondre(Activity a, ShadowActivity.IntentForResult demande, Intent data) {
        shadowOf(a).receiveResult(demande.intent, Activity.RESULT_OK, data);
    }

    private void verifierProfilModifie(MainActivity a) {
        assertEquals("Bonjour, Mohamed 👋", texte(a, R.id.tvBonjour));
        assertEquals("Mohamed Benalia", texte(a, R.id.tvNom));
        assertEquals("Master 2 Développement logiciel", texte(a, R.id.tvFormation));
        assertEquals("Matricule : 2026-2000", texte(a, R.id.tvMatricule));
        assertEquals("mohamed@campus.dz", texte(a, R.id.tvEmail));
        assertEquals(200, largeurImage(a, R.id.imgProfile));
        assertEquals(200, largeurImage(a, R.id.imgHeader));
    }

    private String texte(Activity a, int id) {
        return ((TextView) a.findViewById(id)).getText().toString();
    }

    private int coche(Activity a, int id) {
        return ((RadioGroup) a.findViewById(id)).getCheckedRadioButtonId();
    }

    private int largeurImage(Activity a, int id) {
        BitmapDrawable d = (BitmapDrawable) ((ImageView) a.findViewById(id)).getDrawable();
        assertNotNull(d);
        return d.getBitmap().getWidth();
    }

    /** Dessine tout le contenu du ScrollView, y compris ce qui dépasse de l'écran. */
    private void capture(Activity a, String nom) throws Exception {
        shadowOf(Looper.getMainLooper()).idle();
        View contenu = ((ViewGroup) ((ViewGroup) a.findViewById(android.R.id.content))
                .getChildAt(0)).getChildAt(0);
        contenu.jumpDrawablesToCurrentState(); // terminer l'animation des boutons radio
        Bitmap b = Bitmap.createBitmap(contenu.getWidth(), contenu.getHeight(), Bitmap.Config.ARGB_8888);
        Canvas canvas = new Canvas(b);
        canvas.drawColor(a.getColor(R.color.fond));
        contenu.draw(canvas);
        File dossier = new File("build/captures");
        dossier.mkdirs();
        try (FileOutputStream out = new FileOutputStream(new File(dossier, nom))) {
            b.compress(Bitmap.CompressFormat.PNG, 100, out);
        }
    }
}
