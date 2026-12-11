
package at.fhtw.backend.integration;

import at.fhtw.backend.model.Document;
import at.fhtw.backend.persistence.DocumentRepository;
import at.fhtw.backend.persistence.NoteRepository;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;

import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.postgresql.PostgreSQLContainer;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest(
        webEnvironment = SpringBootTest.WebEnvironment.MOCK
)
@AutoConfigureMockMvc
@Testcontainers
class NoteWorkflowIntegrationTest {

    @Container
    static PostgreSQLContainer postgres =
            new PostgreSQLContainer("postgres:16-alpine");

    @DynamicPropertySource
    static void configureProperties(
            DynamicPropertyRegistry registry) {

        registry.add("spring.datasource.url",
                postgres::getJdbcUrl);

        registry.add("spring.datasource.username",
                postgres::getUsername);

        registry.add("spring.datasource.password",
                postgres::getPassword);
    }

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private DocumentRepository documentRepository;

    @Autowired
    private NoteRepository noteRepository;

    private UUID documentId;
    private String baseUrl;

    @BeforeEach
    void setUp() {

        documentId = UUID.randomUUID();

        Document document = Document.builder()
                .id(documentId)
                .filename("test.pdf")
                .author("Test User")
                .pages(1)
                .build();

        documentRepository.saveAndFlush(document);

        baseUrl = "/api/documents/" + documentId + "/notes";
    }

    @Test
    void completeNoteWorkflow_ShouldSucceed() throws Exception {

        mockMvc.perform(post(baseUrl)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                            {
                                "content": "My first note"
                            }
                            """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.content")
                        .value("My first note"));

        var notes = noteRepository.findByDocumentId(documentId);

        assertThat(notes).hasSize(1);

        UUID noteId = notes.getFirst().getId();
        String noteUrl = baseUrl + "/" + noteId;

        mockMvc.perform(get(noteUrl))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content")
                        .value("My first note"));

        mockMvc.perform(get(baseUrl))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1));

        mockMvc.perform(put(noteUrl)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                            {
                                "content": "Updated note"
                            }
                            """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content")
                        .value("Updated note"));

        assertThat(noteRepository.findById(noteId))
                .isPresent()
                .get()
                .satisfies(note ->
                        assertThat(note.getContent())
                                .isEqualTo("Updated note"));

        mockMvc.perform(delete(noteUrl))
                .andExpect(status().isNoContent());

        mockMvc.perform(get(noteUrl))
                .andExpect(status().isNotFound());

        assertThat(noteRepository.findById(noteId))
                .isEmpty();

        assertThat(noteRepository.findByDocumentId(documentId))
                .isEmpty();
    }
}
