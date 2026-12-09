package service;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Base64;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class QrCodeService {

    @Value("${patient.cdn.root}")
    private String cdnRoot;

    public String findDataUri(long patientId) {
        Path qrCode = Path.of(cdnRoot, String.valueOf(patientId), "qrcode", patientId + "-qrcode.jpeg");

        if (!Files.isRegularFile(qrCode)) {
            return null;
        }

        try {
            byte[] bytes = Files.readAllBytes(qrCode);
            return "data:image/jpeg;base64," + Base64.getEncoder().encodeToString(bytes);
        } catch (Exception exception) {
            return null;
        }
    }
}
