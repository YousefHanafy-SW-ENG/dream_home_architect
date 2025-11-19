Dream Home Architect
====================

Dream Home Architect is an open-source Flutter application that showcases **AI-generated user interfaces** using **GenUI** and **Firebase AI Logic**.The app allows users to describe a room or interior design idea, and the AI responds by generating **actual Flutter UI widgets** such as layout options, mood boards, color palettes, furniture suggestions, budget breakdowns, and more.

All UI elements are produced dynamically through GenUI’s function-driven architecture, using a custom widget catalog created specifically for interior design.

Firebase Setup (Required)
-------------------------

This project uses **Firebase AI Logic**, so Firebase setup is required before running the app.

You must:

1.  Create a Firebase project
    
2.  Enable **Firebase AI Logic API**
    
3.  Add an iOS/Android/Web app to Firebase
    
4.  flutterfire configure
    
5.  Make sure your generated **firebase\_options.dart** is placed correctly
    

For a full walkthrough, follow this video tutorial:[https://youtu.be/nWr6eZKM6no?si=yyXM3\_VEu6rS89d0](https://youtu.be/nWr6eZKM6no?si=yyXM3_VEu6rS89d0)

What the Project Currently Includes
-----------------------------------

*   Integration with GenUI and Firebase AI Logic
    
*   A conversational interface where the AI generates UI instead of plain text
    
*   A custom widget catalog including:
    
    *   RoomSummaryCard
        
    *   LayoutOptionCard
        
    *   ColorPaletteStrip
        
    *   MoodBoardImageStrip
        
    *   FurnitureCard
        
    *   BudgetSummaryCard
        
    *   StyleChipSelector
        
    *   RoomSizeInput
        
    *   TipCard
        
    *   SectionHeader
        
    *   RoomPhoto
        
*   Data-bound interactive inputs (chips, sliders, text fields)
    
*   Asset-based mood board image support
    
*   Smooth, scroll-based chat interface
    
*   A structured system prompt guiding the interior design assistant
    

What We Are Working On
----------------------

Ongoing and planned improvements include:

*   More interior design widgets
    
*   Smarter layout strategies based on room dimensions
    
*   Exportable design summaries (PDF/JSON)
    
*   Improved moodboard image library
    
*   Multi-room design flows
    
*   Better error handling
    
*   Optional offline model support (where possible)
    

Contribute
----------

Contributions are welcome.

You can help by:

*   Adding new widgets to the catalog
    
*   Improving rendering logic
    
*   Enhancing the AI prompt
    
*   Adding assets or example designs
    
*   Fixing bugs and improving stability
    
*   Opening issues and proposing new features
    

Feel free to fork the repository and submit pull requests.Your contributions help shape the future of Dream Home Architect.
