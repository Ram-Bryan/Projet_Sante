package service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import model.Sexe;
import repository.SexeRepository;

@Service
public class SexeService {

    @Autowired
    private SexeRepository sexeRepository;

    public List<Sexe> findAll() {
        return sexeRepository.findAll();
    }

    public Sexe findById(int id) {
        return sexeRepository.findById(id);
    }
}