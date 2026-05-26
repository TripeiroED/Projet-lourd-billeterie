package billeterie.model;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class BilletTest {

    @Test
    void constructorWithReservationIdAndQrCodeUsesDefaultValues() {
        Billet billet = new Billet(12, "qr/test.png");

        assertEquals(0, billet.getId());
        assertEquals(12, billet.getReservationId());
        assertEquals("qr/test.png", billet.getQrCode());
        assertEquals("VALIDE", billet.getStatut());
    }
}
