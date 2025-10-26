//
//  NotesListViewModel.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/11/25.
//  This class handles all business and data fetching logic for NotesDetailView.


import Foundation
import CoreData
import SwiftUI
import Combine
import os

class NotesListViewModel: NSObject, ObservableObject {
    
    // MARK: Dependencies
    private let viewContext: NSManagedObjectContext
    
    private let logger = Logger(subsystem: "com.TurtlezGames.FastNotes", category: "NotesListViewModel")
    
    // Required for ObservableObject
    // Published arrary that will give the notes to list
    @Published var notes: [Note] = []
    
    // Core Data Fetching mechanism
    private var fetchedResultsController: NSFetchedResultsController<Note>!
    
    // Published string for search input, the view will bind this data
    @Published var searchText: String = ""
    
    // Setup
    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.viewContext = context
        super.init()
        
        logger.log("NotesListViewModel: Initializing ")
        
        // Initial Fetch
        setupFetchedResultsController()
        performFetch()
    }
    
    // MARK: Core Data Setup
    private func setupFetchedResultsController() {
        let fetchRequest: NSFetchRequest<Note> = Note.fetchRequest() // this is from the old code, kinda, if i wanted to fetch something else would  I also use this just NSFetchRequest<SomethingElse> = SomethingElse.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \Note.dateCreated, ascending: false)]
        
        fetchedResultsController = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: viewContext,
            sectionNameKeyPath: nil,
            cacheName: nil
        )// is this just the init fetch request? is that why... OOOOOOHH, we made the fetch request before, but we never ran it we pre made it then loaded it in, the edited the property the following lin then we plugged it in
        fetchedResultsController.delegate = self
    }
    
    // Fetches from information from fetched Results controller core data
    private func performFetch() {
        do {
            try fetchedResultsController.performFetch()
            logger.log("performFetch: Successful. Found \(self.fetchedResultsController.fetchedObjects?.count ?? 0) notes.")
            updateNotesFromController()
        } catch {
            print("Failed to perform fetch: \(error.localizedDescription)")
        }
    }
    
    private func updateNotesFromController() {
        DispatchQueue.main.async {
            self.notes = self.fetchedResultsController.fetchedObjects ?? []
            self.logger.log("updateNotesFromController: Published 'notes' array updated. Count: \(self.notes.count)")
        }
    }
    
    // MARK: Actions
    // Add blank note
    // Update to define a default note setup, or for later templates
    func addWrittenNote(){
        let newNote = Note(context: viewContext)
        newNote.id = UUID()
        newNote.name = "New Note"
        newNote.content = ""
        newNote.isDrawing = false
        newNote.dateCreated = Date()
        newNote.dateLastModified = Date()
        newNote.isFavorited = false

        saveContext()
    }
    
    func addDrawingNote(){
        let newNote = Note(context: viewContext)
        newNote.id = UUID()
        newNote.name = "New Note"
        newNote.content = ""
        newNote.isDrawing = true
        newNote.dateCreated = Date()
        newNote.dateLastModified = Date()
        newNote.isFavorited = false

        saveContext()
    }
    // Delete note
    // later check if this is actually deletes it from Cloudkit and coredata
    func delete(note: Note) {
        viewContext.delete(note)
        saveContext()
    }
    
    // ensures that the offset is correct once its deleted and wont cause issues later
    func deleteNotes(offsets: IndexSet) {
        offsets.map { notes[$0] }.forEach(viewContext.delete)
        saveContext()
    }
    
    // Updates search queue
    func updatePredicate(with searchText: String) {
        logger.log("updatePredicate: Search text changed to '\(searchText)'")
        if searchText.isEmpty {
            fetchedResultsController.fetchRequest.predicate = nil
        } else {
            fetchedResultsController.fetchRequest.predicate = NSPredicate(
                format: "name CONTAINS[c] %@ or content CONTAINS[c] %@", // Update this when we add OCR to properly search everything
                searchText, searchText
            )
        }
        
        performFetch()

    }
    
    // MARK: Persistence Helper
    // Saves changes to core data
    private func saveContext() {
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
    }
}

// MARK: NSFetchedResultsControllerDelegate
extension NotesListViewModel: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        logger.log("FRC controllerDidChangeContent: FIRED! Context change detected.")
        updateNotesFromController()
    }
}
