//
//  SearchResult.swift
//  StoreSearch
//

import Foundation

// Глава 32 "Create the data model": результаты из iTunes Store будут нести
// куда больше полей (цена, обложка, жанр и т.д.), чем можно уместить в
// простую строку — заводим отдельный класс, чтобы было куда их добавлять
// по мере продвижения по следующим главам.
class SearchResult {
    var name = ""
    var artistName = ""
}
