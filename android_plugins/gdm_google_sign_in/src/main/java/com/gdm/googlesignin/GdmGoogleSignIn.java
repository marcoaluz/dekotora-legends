package com.gdm.googlesignin;

import android.app.Activity;
import android.os.CancellationSignal;
import android.util.ArraySet;
import android.util.Log;

import androidx.annotation.NonNull;
import androidx.credentials.ClearCredentialStateRequest;
import androidx.credentials.Credential;
import androidx.credentials.CredentialManager;
import androidx.credentials.CredentialManagerCallback;
import androidx.credentials.CredentialOption;
import androidx.credentials.CustomCredential;
import androidx.credentials.GetCredentialRequest;
import androidx.credentials.GetCredentialResponse;
import androidx.credentials.exceptions.ClearCredentialException;
import androidx.credentials.exceptions.GetCredentialCancellationException;
import androidx.credentials.exceptions.GetCredentialException;
import androidx.credentials.exceptions.GetCredentialInterruptedException;
import androidx.credentials.exceptions.GetCredentialProviderConfigurationException;
import androidx.credentials.exceptions.GetCredentialUnsupportedException;
import androidx.credentials.exceptions.NoCredentialException;

import com.google.android.libraries.identity.googleid.GetGoogleIdOption;
import com.google.android.libraries.identity.googleid.GetSignInWithGoogleOption;
import com.google.android.libraries.identity.googleid.GoogleIdTokenCredential;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import java.util.Set;
import java.util.concurrent.Executor;
import java.util.concurrent.Executors;

/**
 * T-457: native "Entrar com Google" for Chrome Dynasty through the Android Credential Manager.
 * Game side: game/scripts/account/client/google_native.gd (Engine.get_singleton("GdmGoogleSignIn")).
 * signIn(webClientId, hashedNonce): Google bottom sheet with the accounts of the phone; with no account to show, the
 * "Sign in with Google" dialog (it can add an account). Answer, always on the Godot thread:
 *   google_id_token(idToken)         the Google ID token (aud = web client id, nonce claim = hashedNonce)
 *   google_failed(code, detail)      code: cancelled | no_credential | interrupted | unsupported | busy | no_activity |
 *                                     bad_credential | failed. detail = exception type (never a token).
 * The ID token is exchanged by the game with Supabase (grant_type=id_token, with the RAW nonce).
 */
public class GdmGoogleSignIn extends GodotPlugin {
    private static final String TAG = "GdmGoogleSignIn";
    private static final String SIGNAL_TOKEN = "google_id_token";
    private static final String SIGNAL_FAILED = "google_failed";

    private final Executor executor = Executors.newSingleThreadExecutor();
    private CancellationSignal pending = null;

    public GdmGoogleSignIn(Godot godot) {
        super(godot);
    }

    @NonNull
    @Override
    public String getPluginName() {
        return "GdmGoogleSignIn";
    }

    @NonNull
    @Override
    public Set<SignalInfo> getPluginSignals() {
        Set<SignalInfo> signals = new ArraySet<>();
        signals.add(new SignalInfo(SIGNAL_TOKEN, String.class));
        signals.add(new SignalInfo(SIGNAL_FAILED, String.class, String.class));
        return signals;
    }

    /** Version of this bridge (the game checks it). */
    @UsedByGodot
    public int bridgeVersion() {
        return 1;
    }

    @UsedByGodot
    public void signIn(String webClientId, String hashedNonce) {
        Activity activity = getActivity();
        if (activity == null) {
            fail("no_activity", "");
            return;
        }
        synchronized (this) {
            if (pending != null) {
                fail("busy", "");
                return;
            }
            pending = new CancellationSignal();
        }
        GetGoogleIdOption sheet = new GetGoogleIdOption.Builder()
                .setServerClientId(webClientId)
                .setFilterByAuthorizedAccounts(false)
                .setAutoSelectEnabled(false)
                .setNonce(hashedNonce)
                .build();
        request(activity, sheet, webClientId, hashedNonce, true);
    }

    @UsedByGodot
    public void cancel() {
        CancellationSignal c;
        synchronized (this) {
            c = pending;
        }
        if (c != null) {
            c.cancel();
        }
    }

    /** "Sair" in the game: forget the account chosen in the Google sheet. */
    @UsedByGodot
    public void signOut() {
        Activity activity = getActivity();
        if (activity == null) {
            return;
        }
        CredentialManager.create(activity).clearCredentialStateAsync(new ClearCredentialStateRequest(),
                new CancellationSignal(), executor, new CredentialManagerCallback<Void, ClearCredentialException>() {
                    @Override
                    public void onResult(Void unused) {
                    }

                    @Override
                    public void onError(@NonNull ClearCredentialException e) {
                        Log.w(TAG, "clearCredentialState: " + e.getType());
                    }
                });
    }

    private void request(Activity activity, CredentialOption option, String webClientId, String hashedNonce,
            boolean firstTry) {
        CancellationSignal signal;
        synchronized (this) {
            signal = pending;
        }
        GetCredentialRequest req = new GetCredentialRequest.Builder().addCredentialOption(option).build();
        CredentialManager.create(activity).getCredentialAsync(activity, req, signal, executor,
                new CredentialManagerCallback<GetCredentialResponse, GetCredentialException>() {
                    @Override
                    public void onResult(GetCredentialResponse response) {
                        handle(response.getCredential());
                    }

                    @Override
                    public void onError(@NonNull GetCredentialException e) {
                        if (firstTry && e instanceof NoCredentialException) {
                            GetSignInWithGoogleOption button = new GetSignInWithGoogleOption.Builder(webClientId)
                                    .setNonce(hashedNonce)
                                    .build();
                            request(activity, button, webClientId, hashedNonce, false);
                            return;
                        }
                        fail(codeOf(e), e.getType());
                    }
                });
    }

    private void handle(Credential credential) {
        if (credential instanceof CustomCredential
                && credential.getType().startsWith("com.google.android.libraries.identity.googleid")) {
            try {
                GoogleIdTokenCredential g = GoogleIdTokenCredential.createFrom(credential.getData());
                finish(SIGNAL_TOKEN, g.getIdToken(), null);
                return;
            } catch (Exception e) {
                fail("bad_credential", e.getClass().getSimpleName());
                return;
            }
        }
        fail("bad_credential", credential.getType());
    }

    private static String codeOf(GetCredentialException e) {
        if (e instanceof GetCredentialCancellationException) {
            return "cancelled";
        }
        if (e instanceof NoCredentialException) {
            return "no_credential";
        }
        if (e instanceof GetCredentialInterruptedException) {
            return "interrupted";
        }
        if (e instanceof GetCredentialProviderConfigurationException
                || e instanceof GetCredentialUnsupportedException) {
            return "unsupported";
        }
        return "failed";
    }

    private void fail(String code, String detail) {
        Log.w(TAG, "sign in failed: " + code + " " + detail);
        finish(SIGNAL_FAILED, code, detail == null ? "" : detail);
    }

    private void finish(String signal, String a, String b) {
        synchronized (this) {
            if (!"busy".equals(a)) {
                pending = null;
            }
        }
        runOnRenderThread(() -> {
            if (b == null) {
                emitSignal(signal, a);
            } else {
                emitSignal(signal, a, b);
            }
        });
    }
}
